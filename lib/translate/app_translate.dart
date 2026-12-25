import 'package:flutter/material.dart';
import 'package:assflutter/translate/en.dart';
import 'package:assflutter/translate/km.dart';

/// Supported app languages.
enum AppLanguage {
  en('English', 'en'),
  km('Khmer (ភាសាខ្មែរ)', 'km');

  final String displayName;
  final String code;

  const AppLanguage(this.displayName, this.code);
}

/// Central controller and lookup helper for English <-> Khmer translations.
///
/// Use [LanguageScope] near the root of the widget tree (above [MaterialApp])
/// and call [AppTranslate.of] inside widgets so they rebuild immediately
/// whenever [setLanguage] is invoked without losing navigation state.
class AppTranslate {
  static final ValueNotifier<AppLanguage> languageNotifier =
      ValueNotifier<AppLanguage>(AppLanguage.en);

  static AppLanguage get currentLanguage => languageNotifier.value;

  static bool get isKhmer => languageNotifier.value == AppLanguage.km;

  static Locale get currentLocale => Locale(languageNotifier.value.code);

  static void setLanguage(AppLanguage lang) {
    if (languageNotifier.value != lang) {
      languageNotifier.value = lang;
    }
  }

  static void toggleLanguage() {
    setLanguage(isKhmer ? AppLanguage.en : AppLanguage.km);
  }

  /// Non-reactive lookup (safe for callbacks, snackbars, and helpers).
  static String tr(String key) {
    final map = isKhmer ? kmTranslations : enTranslations;
    return map[key] ?? enTranslations[key] ?? key;
  }

  /// Reactive lookup that subscribes [context] to [LanguageScope] changes.
  static String of(BuildContext context, String key) {
    context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    return tr(key);
  }

  /// Translates internal shift keys ('Morning', 'Afternoon', 'Evening', 'Night', 'All').
  static String shiftLabel(BuildContext context, String shift) {
    switch (shift) {
      case 'All':
        return of(context, 'all');
      case 'Morning':
        return of(context, 'shift_morning');
      case 'Afternoon':
        return of(context, 'shift_afternoon');
      case 'Evening':
        return of(context, 'shift_evening');
      case 'Night':
        return of(context, 'shift_night');
      default:
        return shift;
    }
  }

  /// Translates internal appointment status keys ('All', 'Upcoming', 'Completed', 'Cancelled').
  static String statusLabel(BuildContext context, String status) {
    switch (status) {
      case 'All':
        return of(context, 'all');
      case 'Upcoming':
        return of(context, 'status_upcoming');
      case 'Completed':
        return of(context, 'status_completed');
      case 'Cancelled':
        return of(context, 'status_cancelled');
      default:
        return status;
    }
  }

  /// Translates medical record categories ('All', 'Lab Report', 'Prescription', 'Doctor Note', 'X-Ray').
  static String categoryLabel(BuildContext context, String category) {
    switch (category) {
      case 'All':
        return of(context, 'all');
      case 'Lab Report':
        return of(context, 'cat_lab_report');
      case 'Prescription':
        return of(context, 'cat_prescription');
      case 'Doctor Note':
        return of(context, 'cat_doctor_note');
      case 'X-Ray':
        return of(context, 'cat_xray');
      default:
        return category;
    }
  }

  /// Translates notification filter pills ('All', 'Unread', 'Appointments', 'System').
  static String notificationFilterLabel(BuildContext context, String filter) {
    switch (filter) {
      case 'All':
        return of(context, 'all');
      case 'Unread':
        return of(context, 'unread');
      case 'Appointments':
        return of(context, 'appointments');
      case 'System':
        return of(context, 'system');
      default:
        return filter;
    }
  }

  /// Translates department names stored in DummyData.
  static String departmentLabel(BuildContext context, String name) {
    switch (name) {
      case 'Cardiology':
        return of(context, 'dept_cardiology');
      case 'Dermatology':
        return of(context, 'dept_dermatology');
      case 'Neurology':
        return of(context, 'dept_neurology');
      case 'Pediatrics':
        return of(context, 'dept_pediatrics');
      case 'Dentistry':
        return of(context, 'dept_dentistry');
      case 'Orthopedics':
        return of(context, 'dept_orthopedics');
      case 'Ophthalmology':
        return of(context, 'dept_ophthalmology');
      case 'General Medicine':
        return of(context, 'dept_general_medicine');
      default:
        return name;
    }
  }

  /// Translates doctor specialization labels stored in DummyData.
  static String specializationLabel(BuildContext context, String spec) {
    switch (spec) {
      case 'Cardiologist':
        return of(context, 'spec_cardiologist');
      case 'Dermatologist':
        return of(context, 'spec_dermatologist');
      case 'Neurologist':
        return of(context, 'spec_neurologist');
      case 'Pediatrician':
        return of(context, 'spec_pediatrician');
      case 'Dentist':
        return of(context, 'spec_dentist');
      case 'Orthopedist':
        return of(context, 'spec_orthopedist');
      default:
        return spec;
    }
  }
}

/// InheritedNotifier wrapping the app so every subscribed screen rebuilds
/// seamlessly when the user switches between English and Khmer.
class LanguageScope extends InheritedNotifier<ValueNotifier<AppLanguage>> {
  LanguageScope({
    super.key,
    required super.child,
  }) : super(notifier: AppTranslate.languageNotifier);
}
