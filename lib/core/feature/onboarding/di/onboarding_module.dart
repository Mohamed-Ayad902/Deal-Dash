import 'package:deal_dash/core/feature/onboarding/data/repository/onboarding_repo.dart';
import 'package:deal_dash/core/feature/onboarding/domain/repository/i_onboarding_repo.dart';
import 'package:deal_dash/core/storage/storage_file.dart';
import 'package:get_it/get_it.dart';

import '../../../../presentation/onboarding/onboarding_cubit.dart';
import '../../../../presentation/splash/splash_cubit.dart';
import '../domain/usecases/change_is_first_time_usecase.dart';
import '../domain/usecases/get_is_first_time_usecase.dart';

Future<void> registerOnboardingModule(GetIt getIt) async {
  getIt.registerLazySingleton<IOnboardingRepo>(() => OnboardingRepo(getIt<IStorageKeyValueFile>()));

  getIt.registerLazySingleton<GetIsFirstTimeUC>(() => GetIsFirstTimeUC(getIt()));
  getIt.registerLazySingleton<ChangeIsFirstTimeUC>(() => ChangeIsFirstTimeUC(getIt()));

  getIt.registerFactory<SplashCubit>(() => SplashCubit(
    getIsFirstTimeUC: getIt(),
  ));

  getIt.registerFactory<OnboardingCubit>(() => OnboardingCubit(
    changeIsFirstTimeUC: getIt(),
  ));
}