import 'package:deal_dash/core/constants/constants.dart';
import 'package:deal_dash/core/storage/storage_extensions.dart';

import '../../../../storage/storage_file.dart';
import '../../domain/repository/i_onboarding_repo.dart';

class OnboardingRepo implements IOnboardingRepo {
  static const _key = Constants.isFirstAppRun;
  final IStorageKeyValueFile storage;

  OnboardingRepo(this.storage);

  @override
  Future<void> changeIsFirstTime() async {
    await storage.storageKV.saveBool(_key, false);
  }

  @override
  Future<bool> getIsFirstTime() async {
    return await storage.storageKV.readBool(_key, true);
  }
}
