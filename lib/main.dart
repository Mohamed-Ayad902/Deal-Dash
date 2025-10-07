import 'package:deal_dash/l10n/app_localizations.dart';
import 'package:deal_dash/presentation/splash/splash_cubit.dart';
import 'package:deal_dash/presentation/splash/splash_screen.dart';
import 'package:deal_dash/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import this package for SystemChrome and SystemUiOverlayStyle
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'di/app_modules.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await provideDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final SystemUiOverlayStyle systemUiOverlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemUiOverlayStyle,
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) {
          return AppThemeWidget(
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: BlocProvider<SplashCubit>(
          create: (_) => getIt<SplashCubit>(),
          child: const SplashScreen(),
        ),
      ),
    );
  }
}