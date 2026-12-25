import 'package:flutter/material.dart';
import 'package:assflutter/component/bookingappointment.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class AppointmentHistoryScreen extends StatefulWidget {
  const AppointmentHistoryScreen({super.key});

  @override
  State<AppointmentHistoryScreen> createState() =>
      _AppointmentHistoryScreenState();
}

class _AppointmentHistoryScreenState extends State<AppointmentHistoryScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  String selectedFilter = 'All';

  List<Map<String, dynamic>> get historyAppointments {
    return DummyData.appointments.where((app) {
      final isPast =
          app['status'] == 'Completed' || app['status'] == 'Cancelled';
      if (!isPast) return false;
      if (selectedFilter == 'All') return true;
      return app['status'] == selectedFilter;
    }).toList();
  }

  void showReviewDialog(String doctorName) {
    double rating = 5.0;
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                '${AppTranslate.of(context, 'review_doctor')} $doctorName',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppTranslate.of(context, 'rate_experience')),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            rating = (index + 1).toDouble();
                          });
                        },
                      );
                    }),
                  ),
                  TextField(
                    controller: textController,
                    decoration: InputDecoration(
                      hintText: AppTranslate.of(context, 'write_feedback'),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(AppTranslate.of(context, 'cancel')),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppTranslate.tr('thank_you_review')),
                        backgroundColor: primaryGreen,
                      ),
                    );
                  },
                  child: Text(AppTranslate.of(context, 'submit')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = historyAppointments;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'menu_appointment_history'),
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryGreen),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: ['All', 'Completed', 'Cancelled'].map((status) {
                  final isSelected = selectedFilter == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(AppTranslate.statusLabel(context, status)),
                      selected: isSelected,
                      selectedColor: primaryGreen,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedFilter = status;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppTranslate.of(context, 'no_history_found'),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final item = list[index];
                        final isCompleted = item['status'] == 'Completed';

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        item['doctorImage'],
                                        width: 55,
                                        height: 55,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) =>
                                            const Icon(Icons.person, size: 50),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['doctorName'],
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            AppTranslate.specializationLabel(
                                              context,
                                              item['doctorSpecialization'],
                                            ),
                                            style: const TextStyle(
                                              color: primaryGreen,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${AppTranslate.of(context, 'date')}: ${item['date']} (${item['fromTime']})',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCompleted
                                            ? Colors.blue.shade50
                                            : Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        AppTranslate.statusLabel(
                                          context,
                                          item['status'],
                                        ),
                                        style: TextStyle(
                                          color: isCompleted
                                              ? Colors.blue.shade800
                                              : Colors.red.shade800,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (item['note'] != null &&
                                    item['note'].toString().isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    '${AppTranslate.of(context, 'consultation_note')}: ${item['note']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                                const Divider(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (isCompleted)
                                      TextButton.icon(
                                        onPressed: () => showReviewDialog(
                                          item['doctorName'],
                                        ),
                                        icon: const Icon(
                                          Icons.star_outline,
                                          size: 16,
                                        ),
                                        label: Text(
                                          AppTranslate.of(context, 'review'),
                                        ),
                                      )
                                    else
                                      const SizedBox.shrink(),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryGreen,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const bookingappointment(),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.repeat, size: 16),
                                      label: Text(
                                        AppTranslate.of(context, 'rebook'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
