import 'dart:async';

import '../exceptions/exception_mapper.dart';
import '../exceptions/exceptions.dart';
import 'base_use_case.dart';
import '../utils/resources.dart';

/// Runs local DS first. If [performRemoteOperation] returns true for the local item,
/// it runs the remote DS and emits remote result; otherwise emits local result.
abstract class UseCaseLocalThenRemote<Domain, Body> extends UseCase<Domain, Body> {
  /// Local data source stream
  Stream<Domain> executeLocal(Body? body);

  /// Remote data source stream
  Stream<Domain> executeRemote(Body? body);

  /// Decide whether to call remote based on local data (can be async).
  Future<bool> performRemoteOperation(Domain? localData);

  @override
  Stream<Resource<Domain>> call({Body? body, bool multipleInvoke = false}) async* {
    final controller = StreamController<Resource<Domain>>();

    if (!multipleInvoke) controller.add(Loading<Domain>());

    // first run local and surface failures to controller
    final localStream = runStream<Domain>(executeLocal(body), body, onResult: (r) {
      if (r is Failure<Domain>) controller.add(r);
    });

    // listen local
    StreamSubscription<Domain>? localSub;
    localSub = localStream.listen((localData) async {
      try {
        final shouldCallRemote = await performRemoteOperation(localData);
        if (shouldCallRemote) {
          // run remote; surface failures to controller
          final remoteStream = runStream<Domain>(executeRemote(body), body, onResult: (r) {
            if (r is Failure<Domain>) controller.add(r);
          });

          // listen remote and forward success states
          remoteStream.listen((remoteData) {
            controller.add(invokeSuccessState(remoteData, body));
            if (!multipleInvoke) controller.add(Loading<Domain>(loading: false));
          }, onError: (_) {
            // errors already handled by runStream
          });

          // we don't await remoteSub here — letting it finish naturally
          // remoteSub will be cleaned up when the parent stream completes and controller closes
        } else {
          // use local only
          controller.add(invokeSuccessState(localData, body));
          if (!multipleInvoke) controller.add(Loading<Domain>(loading: false));
        }
      }  catch (e, st) {
        final customException = e is CustomException ? e : toCustomException(e, st);
        controller.add(Failure<Domain>(customException));
        controller.add(Loading<Domain>(loading: false));
      }

  }, onError: (_) {
      // errors already handled in runStream
    });

    // stream the controller's events to caller
    yield* controller.stream;

    // cleanup
    await localSub.cancel();
    await controller.close();
  }
}
