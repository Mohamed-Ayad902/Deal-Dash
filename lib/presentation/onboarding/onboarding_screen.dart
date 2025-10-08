import 'dart:async';

import 'package:deal_dash/core/extensions/context_extensions.dart';
import 'package:deal_dash/presentation/onboarding/onboarding_contract.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/feature/onboarding/domain/models/onboarding_page_data.dart';
import '../../di/app_modules.dart';
import '../components/utils.dart';
import '../onboarding/onboarding_cubit.dart';
import '../theme/app_theme.dart';
import '../theme/window_size_class.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  StreamSubscription? _effectsSub;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _effectsSub = context.read<OnboardingCubit>().effects.listen((eff) {
      switch (eff) {
        case NavigateToLogin():
          if (!mounted) return;
          // here we should navigate to create login screen
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => BlocProvider<OnboardingCubit>(
                create: (_) => getIt<OnboardingCubit>(),
                child: OnboardingScreen(),
              ),
            ),
          );
          return;
      }
    });
  }

  @override
  void dispose() {
    _effectsSub?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Widget _content(PageData data) {
    final dimens = AppTheme.dimensOf(context);
    final colors = AppTheme.colorsOf(context);
    final typo = AppTheme.textThemeOf(context);
    final orientation = AppTheme.orientationOf(context);

    switch (orientation) {
      case OrientationMode.portrait:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(dimens.large),
              child: Image.asset(
                data.imagePath,
                height: dimens.unexpected * 2,
                width: dimens.unexpected + dimens.massive,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: dimens.medium),
            Text(
              data.title,
              style: typo.headlineMedium?.copyWith(color: colors.onSurface),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: dimens.small),
            Text(
              data.description,
              style: typo.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        );
      case OrientationMode.landscape:
        return Row(
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(dimens.small),
                child: Image.asset(
                  data.imagePath,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: dimens.medium),
            Expanded(
              flex: 5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.title,
                      style: typo.headlineMedium
                          ?.copyWith(color: colors.onSurface)),
                  SizedBox(height: dimens.small),
                  Text(data.description,
                      style: typo.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dimens = AppTheme.dimensOf(context);
    final colors = AppTheme.colorsOf(context);
    final typo = AppTheme.textThemeOf(context);
    final strings = context.localization;
    final onboardingPages = context.onboardingPages;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(dimens.small),
          child: Column(
            children: [
              Expanded(
                child: Positioned.fill(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingPages.length,
                    onPageChanged: (page) =>
                        setState(() => _currentPage = page),
                    itemBuilder: (context, index) {
                      final data = onboardingPages[index];
                      // return OnboardingPage(data: data);
                      return _content(data);
                    },
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DotsIndicator(
                    pageCount: onboardingPages.length,
                    currentPage: _currentPage,
                    selectedColor: colors.primary,
                    unselectedColor: colors.onSurface.withValues(alpha: 0.2),
                  ),
                  SizedBox(height: dimens.medium),
                  SizedBox(
                    width: double.infinity,
                    height: dimens.huge,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(dimens.huge)),
                      ),
                      onPressed: () =>
                          context.read<OnboardingCubit>().finishOnboarding(),
                      child: Text(
                        strings.createAccount,
                        style:
                            typo.titleMedium?.copyWith(color: colors.onPrimary),
                      ),
                    ),
                  ),
                  SizedBox(height: dimens.extraSmall),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () =>
                          context.read<OnboardingCubit>().finishOnboarding(),
                      child: Text(
                        strings.alreadyHaveAccount,
                        style: typo.bodyMedium?.copyWith(color: colors.primary),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
