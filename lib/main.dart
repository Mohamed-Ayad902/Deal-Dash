import 'package:deal_dash/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) {
          return AppThemeWidget(
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: Scaffold(
          body: Center(
            child: Text("Welcome To Deal Dash! 🤩"),
          ),
        ));
  }
}
