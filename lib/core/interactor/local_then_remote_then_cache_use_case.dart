import 'dart:async';

import '../exceptions/exception_mapper.dart';
import '../exceptions/exceptions.dart';
import 'base_use_case.dart';
import '../utils/resources.dart';

/// Run local first; if remote needed -> call remote, optionally cache remote result locally.
abstract class UseCaseLocalThenRemoteThenCache<Domain, Body> extends UseCase<Domain, Body> {
  /// Local data source stream
  Stream<Domain> executeLocal(Body? body);

  /// Remote data source stream
  Stream<Domain> executeRemote(Body? body);

  /// Should we call remote given the local data?
  Future<bool> performRemoteOperation(Domain? localData);

  /// Should we cache the remote data locally?
  Future<bool> performLocalOperation(Domain remoteData);

  /// perform the local cache operation
  Future<void> executeLocalOperation(Domain remoteData, Body? body);

  @override
  Stream<Resource<Domain>> call({Body? body, bool multipleInvoke = false}) async* {
    final controller = StreamController<Resource<Domain>>();

    if (!multipleInvoke) controller.add(Loading<Domain>());

    final localStream = runStream<Domain>(executeLocal(body), body, onResult: (r) {
      if (r is Failure<Domain>) controller.add(r);
    });

    StreamSubscription<Domain>? localSub;
    localSub = localStream.listen((localData) async {
      try {
        final shouldCallRemote = await performRemoteOperation(localData);
        if (shouldCallRemote) {
          final remoteStream = runStream<Domain>(executeRemote(body), body, onResult: (r) {
            if (r is Failure<Domain>) controller.add(r);
          });

          remoteStream.listen((remoteData) async {
            try {
              if (await performLocalOperation(remoteData)) {
                await executeLocalOperation(remoteData, body);
              }
            } catch (e) {
              // swallow cache errors by default
            } finally {
              controller.add(invokeSuccessState(remoteData, body));
              if (!multipleInvoke) controller.add(Loading<Domain>(loading: false));
            }
          }, onError: (_) {});
        } else {
          controller.add(invokeSuccessState(localData, body));
          if (!multipleInvoke) controller.add(Loading<Domain>(loading: false));
        }
      } catch (e, st) {
        final customException = e is CustomException ? e : toCustomException(e, st);
        controller.add(Failure<Domain>(customException));
        controller.add(Loading<Domain>(loading: false));
      }
    }, onError: (_) {});

    try {
      yield* controller.stream;
    } finally {
      await localSub.cancel();
      await controller.close();
    }
  }
}