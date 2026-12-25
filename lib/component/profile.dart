import 'package:flutter/material.dart';
import 'package:assflutter/component/settings.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  void openEditProfileDialog() {
    final nameCtrl = TextEditingController(text: DummyData.userProfile['name']);
    final emailCtrl = TextEditingController(
      text: DummyData.userProfile['email'],
    );
    final phoneCtrl = TextEditingController(
      text: DummyData.userProfile['phone'],
    );
    final addressCtrl = TextEditingController(
      text: DummyData.userProfile['address'],
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppTranslate.of(ctx, 'edit_profile'),
          style: const TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: AppTranslate.of(ctx, 'full_name'),
                ),
              ),
              TextField(
                controller: emailCtrl,
                decoration: InputDecoration(
                  labelText: AppTranslate.of(ctx, 'email_address'),
                ),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: InputDecoration(
                  labelText: AppTranslate.of(ctx, 'phone_number'),
                ),
              ),
              TextField(
                controller: addressCtrl,
                decoration: InputDecoration(
                  labelText: AppTranslate.of(ctx, 'address'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppTranslate.of(ctx, 'cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                DummyData.userProfile['name'] = nameCtrl.text.trim();
                DummyData.userProfile['email'] = emailCtrl.text.trim();
                DummyData.userProfile['phone'] = phoneCtrl.text.trim();
                DummyData.userProfile['address'] = addressCtrl.text.trim();
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppTranslate.tr('profile_updated')),
                  backgroundColor: primaryGreen,
                ),
              );
            },
            child: Text(AppTranslate.of(ctx, 'save')),
          ),
        ],
      ),
    );
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppTranslate.of(ctx, 'logout')),
        content: Text(AppTranslate.of(ctx, 'logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppTranslate.of(ctx, 'cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppTranslate.tr('logged_out'))),
              );
            },
            child: Text(AppTranslate.of(ctx, 'logout')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = DummyData.userProfile;
    final totalApp = DummyData.appointments.length;
    final completedApp = DummyData.appointments
        .where((a) => a['status'] == 'Completed')
        .length;
    final recordsCount = DummyData.medicalRecords.length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'my_profile'),
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryGreen),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // User Card Header
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 35,
                        backgroundColor: primaryGreen,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  profile['name'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    profile['bloodGroup'] ?? 'O+',
                                    style: TextStyle(
                                      color: Colors.red.shade900,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              profile['email'] ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile['phone'] ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: primaryGreen),
                        onPressed: openEditProfileDialog,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Quick Stats Row
              Row(
                children: [
                  Expanded(
                    child: buildStatCard(
                      label: AppTranslate.of(context, 'stat_appointments'),
                      value: '$totalApp',
                      icon: Icons.calendar_month,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: buildStatCard(
                      label: AppTranslate.of(context, 'stat_completed'),
                      value: '$completedApp',
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: buildStatCard(
                      label: AppTranslate.of(context, 'stat_records'),
                      value: '$recordsCount',
                      icon: Icons.folder,
                      color: Colors.amber.shade800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Account Options Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline,
                        color: primaryGreen,
                      ),
                      title: Text(AppTranslate.of(context, 'personal_details')),
                      subtitle: Text(
                        AppTranslate.of(context, 'personal_details_sub'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: openEditProfileDialog,
                    ),
                    const Divider(height: 1, indent: 50),
                    ListTile(
                      leading: const Icon(
                        Icons.medical_information_outlined,
                        color: primaryGreen,
                      ),
                      title: Text(AppTranslate.of(context, 'medical_history')),
                      subtitle: Text(
                        AppTranslate.of(context, 'medical_history_sub'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(
                              AppTranslate.of(ctx, 'medical_summary'),
                            ),
                            content: Text(
                              '${AppTranslate.of(ctx, 'blood_type')}: ${profile['bloodGroup']}\n'
                              '${AppTranslate.of(ctx, 'age')}: ${profile['age']} ${AppTranslate.of(ctx, 'years')}\n'
                              '${AppTranslate.of(ctx, 'gender')}: ${profile['gender']}\n'
                              '${AppTranslate.of(ctx, 'address')}: ${profile['address']}\n'
                              '${AppTranslate.of(ctx, 'emergency_contact')}: ${profile['emergencyContact']}',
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
                        Icons.payment_outlined,
                        color: primaryGreen,
                      ),
                      title: Text(AppTranslate.of(context, 'payment_methods')),
                      subtitle: Text(
                        AppTranslate.of(context, 'payment_methods_sub'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppTranslate.tr('payment_connected')),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 50),
                    ListTile(
                      leading: const Icon(
                        Icons.settings_outlined,
                        color: primaryGreen,
                      ),
                      title: Text(AppTranslate.of(context, 'settings')),
                      subtitle: Text(AppTranslate.of(context, 'settings_sub')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 50),
                    ListTile(
                      leading: const Icon(
                        Icons.help_outline,
                        color: primaryGreen,
                      ),
                      title: Text(AppTranslate.of(context, 'help_support')),
                      subtitle: Text(
                        AppTranslate.of(context, 'help_support_sub'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(AppTranslate.of(ctx, 'help_support')),
                            content: const Text(
                              'Hospital Hotline: 1800-200-888\n'
                              'Emergency: 119\n'
                              'Email: support@doctorappointment.com',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(AppTranslate.of(ctx, 'close')),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: showLogoutDialog,
                  icon: const Icon(Icons.logout),
                  label: Text(
                    AppTranslate.of(context, 'log_out'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
