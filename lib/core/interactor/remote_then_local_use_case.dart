import 'dart:async';

import 'base_use_case.dart';
import '../utils/resources.dart';

/// Runs remote first and optionally persists (cache) the remote item locally.
abstract class UseCaseRemoteThenCache<Domain, Body> extends UseCase<Domain, Body> {
  /// Remote data source stream
  Stream<Domain> executeRemote(Body? body);

  /// Called to decide whether to perform a local operation for caching (sync).
  Future<bool> performLocalOperation(Domain domain);

  /// Called to persist/cache the domain item locally (async).
  Future<void> executeLocalOperation(Domain domain, Body? body);

  @override
  Stream<Resource<Domain>> call({Body? body, bool multipleInvoke = false}) async* {
    final controller = StreamController<Resource<Domain>>();

    if (!multipleInvoke) controller.add(Loading<Domain>());

    final remoteStream = runStream<Domain>(executeRemote(body), body, onResult: (r) {
      if (r is Failure<Domain>) controller.add(r);
    });

    final remoteSub = remoteStream.listen((remoteData) async {
      try {
        if (await performLocalOperation(remoteData)) {
          await executeLocalOperation(remoteData, body);
        }
      } catch (e) {
        // default: don't fail the main flow on cache error.
        // If you want to surface cache failures, map & emit:
        // final customException = e is CustomException ? e : toCustomException(e, st);
        // controller.add(Failure<Domain>(customException));
        // don't fail the whole flow on cache error; optionally emit a failure resource if desired
      } finally {
        controller.add(invokeSuccessState(remoteData, body));
        if (!multipleInvoke) controller.add(Loading<Domain>(loading: false));
      }
    }, onError: (_) {
    });

    yield* controller.stream;

    await remoteSub.cancel();
    await controller.close();
  }
}
