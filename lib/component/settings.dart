import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  bool pushNotifications = true;
  bool emailReminders = true;
  bool darkMode = false;
  bool soundEnabled = true;
  String selectedLanguage = 'English';

  void openLanguageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Khmer (ភាសាខ្មែរ)'].map((lang) {
            return RadioListTile<String>(
              activeColor: primaryGreen,
              title: Text(lang),
              value: lang,
              groupValue: selectedLanguage,
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    selectedLanguage = val;
                  });
                  Navigator.pop(ctx);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                'NOTIFICATIONS & PREFERENCES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  SwitchListTile(
                    activeTrackColor: primaryGreen,
                    secondary: const Icon(Icons.notifications_active_outlined, color: primaryGreen),
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive instant appointment updates'),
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
                    secondary: const Icon(Icons.email_outlined, color: primaryGreen),
                    title: const Text('Email Reminders'),
                    subtitle: const Text('Get email confirmations and reminders'),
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
                    secondary: const Icon(Icons.volume_up_outlined, color: primaryGreen),
                    title: const Text('Sound & Vibration'),
                    subtitle: const Text('Alert sound for upcoming appointments'),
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

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                'DISPLAY & LANGUAGE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  SwitchListTile(
                    activeTrackColor: primaryGreen,
                    secondary: const Icon(Icons.dark_mode_outlined, color: primaryGreen),
                    title: const Text('Dark Theme'),
                    subtitle: const Text('Switch between light and dark visual mode'),
                    value: darkMode,
                    onChanged: (val) {
                      setState(() {
                        darkMode = val;
                      });
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  ListTile(
                    leading: const Icon(Icons.language, color: primaryGreen),
                    title: const Text('Language'),
                    subtitle: Text(selectedLanguage),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openLanguageDialog,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                'LEGAL & ABOUT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined, color: primaryGreen),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Privacy Policy'),
                          content: const Text(
                            'Your health data and personal records are encrypted and kept strictly confidential according to medical privacy standards.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  ListTile(
                    leading: const Icon(Icons.article_outlined, color: primaryGreen),
                    title: const Text('Terms of Service'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Terms of Service'),
                          content: const Text(
                            'By using Doctor Appointment App, you agree to follow healthcare consultation rules and respect appointment schedules.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50),
                  const ListTile(
                    leading: Icon(Icons.info_outline, color: primaryGreen),
                    title: Text('App Version'),
                    subtitle: Text('Version 1.0.0+1 (Build 2025)'),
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
