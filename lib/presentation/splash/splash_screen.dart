import 'dart:async';

import 'package:deal_dash/core/extensions/context_extensions.dart';
import 'package:deal_dash/core/utils/logger.dart';
import 'package:deal_dash/presentation/onboarding/onboarding_cubit.dart';
import 'package:deal_dash/presentation/onboarding/onboarding_screen.dart';
import 'package:deal_dash/presentation/splash/splash_contract.dart';
import 'package:deal_dash/presentation/splash/splash_cubit.dart';
import 'package:deal_dash/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../di/app_modules.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  StreamSubscription<SplashSideEffects>? _effectsSubscription;

  @override
  void initState() {
    super.initState();
    _effectsSubscription = context.read<SplashCubit>().effects.listen(_handleEffects);
  }

  @override
  void dispose() {
    _effectsSubscription?.cancel();
    super.dispose();
  }

  void _handleEffects(SplashSideEffects effect) {
    if (!mounted) return;

    switch (effect) {
      case NavigateToLogin():
        logInfo("NavigateToLogin");
        return;
      case NavigateToOnboarding():
        _navigateToOnboarding();
        return;
      case NavigateToHome():
        logInfo("NavigateToHome");
        return;
    }
  }

  void _navigateToOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BlocProvider<OnboardingCubit>(
          create: (_) => getIt<OnboardingCubit>(),
          child: OnboardingScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dimens = AppTheme.dimensOf(context);
    final colors = AppTheme.colorsOf(context);
    final typo = AppTheme.textThemeOf(context);
    final strings = context.localization;

    return Scaffold(
      backgroundColor: colors.primary,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  strings.appName,
                  style: typo.displayMedium?.copyWith(color: Colors.white),
                ),
                Text(
                  strings.appTitle,
                  style: typo.bodyMedium?.copyWith(color: Colors.white),
                )
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: dimens.smallMedium),
              child: Text(
                strings.appVersion,
                style: typo.bodyMedium?.copyWith(color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }
}
