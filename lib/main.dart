import 'package:assflutter/component/auth.dart';
import 'package:assflutter/component/snowfall_widget.dart';
import 'package:assflutter/data/theme_state.dart';
import 'package:assflutter/translate/app_translate.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      child: ValueListenableBuilder<AppLanguage>(
        valueListenable: AppTranslate.languageNotifier,
        builder: (context, lang, _) {
          return ValueListenableBuilder<ThemeMode>(
            valueListenable: appThemeModeNotifier,
            builder: (context, themeMode, _) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: AppTranslate.tr('app_title'),
                theme: ThemeData(
                  brightness: Brightness.light,
                  fontFamily: 'Khmer OS Siemreap',
                  scaffoldBackgroundColor: const Color(0xFFF8F9FA),
                  appBarTheme: const AppBarTheme(
                    backgroundColor: Colors.white,
                    foregroundColor: Color(0xFF1B5E20),
                  ),
                ),
                darkTheme: ThemeData(
                  brightness: Brightness.dark,
                  fontFamily: 'Khmer OS Siemreap',
                  scaffoldBackgroundColor: const Color(0xFF121212),
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF1B5E20),
                    brightness: Brightness.dark,
                  ),
                  appBarTheme: const AppBarTheme(
                    backgroundColor: Color(0xFF1E1E1E),
                    foregroundColor: Colors.white,
                  ),
                ),
                themeMode: themeMode,
                builder: (context, child) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      child!,
                      const Positioned.fill(child: SnowfallWidget()),
                    ],
                  );
                },
                home: const LoginScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
