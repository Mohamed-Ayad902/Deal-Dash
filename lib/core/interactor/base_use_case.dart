import 'dart:async';

import '../exceptions/exception_mapper.dart';
import '../exceptions/exceptions.dart';
import '../utils/resources.dart';

abstract class UseCase<Domain, Body> {
  /// Returns a stream of Resource<Domain>
  Stream<Resource<Domain>> call({Body? body, bool multipleInvoke = false});


  /// optionally used when you want to listen with a callback
  void invokeWithCallback(void Function(Resource<Domain>) onResult,
      {Body? body, bool multipleInvoke = false}) {
    call(body: body, multipleInvoke: multipleInvoke).listen(onResult);
  }


  /// The subclass supplies the stream that yields Domain objects.
  Stream<Domain> execute(Body? body);


  /// Allows subclasses to transform/validate the domain result before emitting Success
  Resource<Domain>? validateResponseModel(Domain domain, Body? body) => null;


  /// Allows subclasses to transform/validate failures
  Resource<Domain>? validateFailureResponse(CustomException exception, Body? body) => null;


  Resource<Domain> invokeSuccessState(Domain domain, Body? body) {
    return validateResponseModel(domain, body) ?? Success(domain);
  }


  Resource<Domain> _invokeFailureState(CustomException exception, Body? body) {
    return validateFailureResponse(exception, body) ?? Failure(exception);
  }


  /// runStream centralizes error handling for all use cases. Repositories / DS NEVER try/catch.
  Stream<T> runStream<T>(Stream<T> requestExecution, Body? body,
      {required void Function(Resource<Domain>) onResult}) {
    final transformer = StreamTransformer<T, T>.fromHandlers(
      handleError: (error, stack, sink) {
        final customException = error is CustomException ? error : toCustomException(error, stack);
        onResult(_invokeFailureState(customException, body));
        onResult(Loading(loading: false));
        sink.addError(customException, stack);
      },
    );
    return requestExecution.transform(transformer);
  }
}