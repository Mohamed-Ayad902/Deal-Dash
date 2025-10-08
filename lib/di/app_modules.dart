import 'package:deal_dash/di/storage_module.dart';
import 'package:get_it/get_it.dart';

import '../core/feature/onboarding/di/onboarding_module.dart';
import 'network_module.dart';

final getIt = GetIt.instance;

Future<void> provideDependencies({bool autoStartGetNotes = false}) async {
  await registerStorageModule(getIt);
  await registerNetworkModule(getIt);
  await registerOnboardingModule(getIt);
}