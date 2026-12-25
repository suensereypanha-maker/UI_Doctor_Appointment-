import 'package:flutter/material.dart';
import 'package:assflutter/component/bookingappointment.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class AvailableTimeScreen extends StatefulWidget {
  final String? initialShift;

  const AvailableTimeScreen({super.key, this.initialShift});

  @override
  State<AvailableTimeScreen> createState() => _AvailableTimeScreenState();
}

class _AvailableTimeScreenState extends State<AvailableTimeScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  late String selectedShift;

  final Map<String, List<String>> shiftSlots = {
    'Morning': ['08:00 AM', '09:00 AM', '10:00 AM', '11:00 AM'],
    'Afternoon': ['01:00 PM', '02:00 PM', '03:00 PM', '04:00 PM'],
    'Evening': ['05:00 PM', '06:00 PM', '07:00 PM'],
    'Night': ['08:00 PM', '09:00 PM', '10:00 PM'],
  };

  @override
  void initState() {
    super.initState();
    selectedShift = widget.initialShift ?? 'Morning';
  }

  List<Map<String, dynamic>> get filteredDoctors {
    if (selectedShift == 'All') return DummyData.doctors;
    return DummyData.doctors.where((doc) {
      final List shifts = doc['shifts'] ?? [];
      return shifts.contains(selectedShift);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final doctorsList = filteredDoctors;
    final shifts = ['All', 'Morning', 'Afternoon', 'Evening', 'Night'];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'available_working_hours'),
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
            // Shift Selector Horizontal ListView
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: shifts.length,
                  itemBuilder: (context, index) {
                    final shift = shifts[index];
                    final isSelected = selectedShift == shift;

                    return Container(
                      margin: const EdgeInsets.only(right: 10),
                      child: FilterChip(
                        selected: isSelected,
                        label: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: isSelected ? Colors.white : primaryGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(AppTranslate.shiftLabel(context, shift)),
                          ],
                        ),
                        selectedColor: primaryGreen,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        backgroundColor: Colors.grey.shade100,
                        onSelected: (bool selected) {
                          if (selected) {
                            setState(() {
                              selectedShift = shift;
                            });
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Doctor Schedules List
            Expanded(
              child: doctorsList.isEmpty
                  ? Center(
                      child: Text(
                        AppTranslate.of(context, 'no_doctors_shift'),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: doctorsList.length,
                      itemBuilder: (context, index) {
                        final doc = doctorsList[index];
                        final docShifts =
                            (doc['shifts'] as List<String>? ?? []);
                        final availableDays =
                            (doc['availableDays'] as List<String>? ?? []).join(
                              ', ',
                            );

                        final displaySlots = selectedShift == 'All'
                            ? shiftSlots['Morning']!
                            : (shiftSlots[selectedShift] ??
                                  shiftSlots['Morning']!);

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 16),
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
                                        doc['image'],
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
                                            doc['name'],
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            AppTranslate.specializationLabel(
                                              context,
                                              doc['specialization'],
                                            ),
                                            style: const TextStyle(
                                              color: primaryGreen,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${AppTranslate.of(context, 'days')}: $availableDays',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 20),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color: primaryGreen,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${AppTranslate.of(context, 'available_shifts')}: ${docShifts.map((s) => AppTranslate.shiftLabel(context, s)).join(', ')}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppTranslate.of(context, 'select_time_slot'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: displaySlots.map((slot) {
                                    return ActionChip(
                                      avatar: const Icon(
                                        Icons.add_alarm,
                                        size: 14,
                                        color: primaryGreen,
                                      ),
                                      label: Text(slot),
                                      labelStyle: const TextStyle(
                                        color: primaryGreen,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      backgroundColor: Colors.green.shade50,
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const bookingappointment(),
                                          ),
                                        );
                                      },
                                    );
                                  }).toList(),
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
