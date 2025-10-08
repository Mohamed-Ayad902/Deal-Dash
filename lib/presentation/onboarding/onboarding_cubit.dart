import 'dart:async';

import 'package:deal_dash/presentation/onboarding/onboarding_contract.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/feature/onboarding/domain/usecases/change_is_first_time_usecase.dart';
import '../../core/utils/resources.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final _effectController = StreamController<OnboardingEffects>.broadcast();
  final ChangeIsFirstTimeUC changeIsFirstTimeUC;

  Stream<OnboardingEffects> get effects => _effectController.stream;

  OnboardingCubit({required this.changeIsFirstTimeUC}) : super(OnboardingState());

  void finishOnboarding() async {
    await for (final res in changeIsFirstTimeUC.call()) {
      switch (res) {
        case Loading<void>():
          return;
        case Success<void>() || Failure<void>():
          _effectController.add(NavigateToLogin());
          return;
      }
    }
  }
}
