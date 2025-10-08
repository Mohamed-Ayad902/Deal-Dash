import 'package:deal_dash/core/feature/onboarding/domain/repository/i_onboarding_repo.dart';
import 'package:deal_dash/core/interactor/local_use_case.dart';

import '../../../../utils/unit.dart';

class ChangeIsFirstTimeUC extends UseCaseLocal<void, Unit> {
  final IOnboardingRepo _repo;

  ChangeIsFirstTimeUC(this._repo);

  @override
  Stream<void> execute(Unit? body) async* {
    await _repo.changeIsFirstTime();
  }
}
