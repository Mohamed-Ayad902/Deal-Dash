import 'dart:async';

import 'package:deal_dash/presentation/splash/splash_contract.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/feature/onboarding/domain/usecases/get_is_first_time_usecase.dart';
import '../../core/utils/resources.dart';

class SplashCubit extends Cubit<SplashState> {
  final _effectController = StreamController<SplashSideEffects>.broadcast();
  final GetIsFirstTimeUC getIsFirstTimeUC;

  Stream<SplashSideEffects> get effects => _effectController.stream;

  SplashCubit({required this.getIsFirstTimeUC}) : super(SplashState()) {
    _checkNavigation();
  }

  void _checkNavigation() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    await for (final res in getIsFirstTimeUC.call()) {
      switch (res) {
        case Success<bool>():
          _effectController
              .add(res.data ? NavigateToOnboarding() : NavigateToLogin());
          return;
        case Loading<bool>():
          continue;
        case Failure<bool>():
          _effectController.add(NavigateToLogin());
          return;
      }
    }
  }

  @override
  Future<void> close() {
    _effectController.close();
    return super.close();
  }
}
