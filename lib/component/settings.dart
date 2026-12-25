import 'package:flutter/material.dart';
import 'package:assflutter/data/theme_state.dart';
import 'package:assflutter/translate/app_translate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  bool pushNotifications = true;
  bool emailReminders = true;
  bool darkMode = appThemeModeNotifier.value == ThemeMode.dark;
  bool soundEnabled = true;

  void openLanguageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppTranslate.of(ctx, 'select_language')),
        content: RadioGroup<AppLanguage>(
          groupValue: AppTranslate.currentLanguage,
          onChanged: (val) {
            if (val != null) {
              AppTranslate.setLanguage(val);
              Navigator.pop(ctx);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: AppLanguage.values.map((lang) {
              return RadioListTile<AppLanguage>(
                activeColor: primaryGreen,
                title: Text(lang.displayName),
                value: lang,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppTranslate.of(context, key);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          t('settings'),
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryGreen),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                t('section_notifications'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    activeTrackColor: primaryGreen,
                    secondary: const Icon(
                      Icons.notifications_active_outlined,
                      color: primaryGreen,
                    ),
                    title: Text(t('push_notifications')),
                    subtitle: Text(t('push_notifications_sub')),
                    value: pushNotifications,
                    onChanged: (val) {
                      setState(() {
                        pushNotifications = val;
                      });
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  SwitchListTile(
                    activeTrackColor: primaryGreen,
                    secondary: const Icon(
                      Icons.email_outlined,
                      color: primaryGreen,
                    ),
                    title: Text(t('email_reminders')),
                    subtitle: Text(t('email_reminders_sub')),
                    value: emailReminders,
                    onChanged: (val) {
                      setState(() {
                        emailReminders = val;
                      });
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  SwitchListTile(
                    activeTrackColor: primaryGreen,
                    secondary: const Icon(
                      Icons.volume_up_outlined,
                      color: primaryGreen,
                    ),
                    title: Text(t('sound_vibration')),
                    subtitle: Text(t('sound_vibration_sub')),
                    value: soundEnabled,
                    onChanged: (val) {
                      setState(() {
                        soundEnabled = val;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                t('section_display_language'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    activeTrackColor: primaryGreen,
                    secondary: const Icon(
                      Icons.dark_mode_outlined,
                      color: primaryGreen,
                    ),
                    title: Text(t('dark_theme')),
                    subtitle: Text(t('dark_theme_sub')),
                    value: darkMode,
                    onChanged: (val) {
                      setState(() {
                        darkMode = val;
                        appThemeModeNotifier.value = val
                            ? ThemeMode.dark
                            : ThemeMode.light;
                      });
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  ListTile(
                    leading: const Icon(Icons.language, color: primaryGreen),
                    title: Text(t('language')),
                    subtitle: Text(AppTranslate.currentLanguage.displayName),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openLanguageDialog,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                t('section_legal_about'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.privacy_tip_outlined,
                      color: primaryGreen,
                    ),
                    title: Text(t('privacy_policy')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(AppTranslate.of(ctx, 'privacy_policy')),
                          content: Text(
                            AppTranslate.of(ctx, 'privacy_policy_body'),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(AppTranslate.of(ctx, 'ok')),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  ListTile(
                    leading: const Icon(
                      Icons.article_outlined,
                      color: primaryGreen,
                    ),
                    title: Text(t('terms_of_service')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(AppTranslate.of(ctx, 'terms_of_service')),
                          content: Text(
                            AppTranslate.of(ctx, 'terms_of_service_body'),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(AppTranslate.of(ctx, 'ok')),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  ListTile(
                    leading: const Icon(
                      Icons.info_outline,
                      color: primaryGreen,
                    ),
                    title: Text(t('app_version')),
                    subtitle: Text(t('app_version_value')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
