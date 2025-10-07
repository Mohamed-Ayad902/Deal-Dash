import 'package:deal_dash/core/feature/onboarding/domain/repository/i_onboarding_repo.dart';
import 'package:deal_dash/core/interactor/local_use_case.dart';

import '../../../../utils/unit.dart';

class GetIsFirstTimeUC extends UseCaseLocal<bool, Unit> {
  final IOnboardingRepo _repo;

  GetIsFirstTimeUC(this._repo);

  @override
  Stream<bool> execute(Unit? body) async* {
    yield await _repo.getIsFirstTime();
  }
}
