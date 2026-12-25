import 'package:assflutter/component/home.dart';
import 'package:assflutter/translate/app_translate.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      child: ValueListenableBuilder<AppLanguage>(
        valueListenable: AppTranslate.languageNotifier,
        builder: (context, lang, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppTranslate.tr('app_title'),
            theme: ThemeData(
              fontFamily: 'Khmer OS Siemreap',
            ),
            home: const home(),
          );
        },
      ),
    );
  }
}
