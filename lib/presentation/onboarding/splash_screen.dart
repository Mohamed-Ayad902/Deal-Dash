import 'package:deal_dash/core/extensions/context_extensions.dart';
import 'package:deal_dash/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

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
        ));
  }
}
