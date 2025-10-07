abstract class IOnboardingRepo {
  Future<bool> getIsFirstTime();

  Future<void> changeIsFirstTime();
}
