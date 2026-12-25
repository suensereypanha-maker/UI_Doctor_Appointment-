import 'package:flutter/material.dart';
import 'package:assflutter/component/bookingappointment.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class MyAppointments extends StatefulWidget {
  const MyAppointments({super.key});

  @override
  State<MyAppointments> createState() => _MyAppointmentsState();
}

class _MyAppointmentsState extends State<MyAppointments> {
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color accentRed = Color(0xFFEF5350);

  String selectedFilter = 'All';
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredAppointments {
    return DummyData.appointments.where((app) {
      final matchesFilter =
          selectedFilter == 'All' || app['status'] == selectedFilter;
      final doctorName = (app['doctorName'] ?? '').toString().toLowerCase();
      final spec = (app['doctorSpecialization'] ?? '').toString().toLowerCase();
      final matchesSearch =
          doctorName.contains(searchQuery.toLowerCase()) ||
          spec.contains(searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }

  void cancelAppointment(int id, String doctorName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppTranslate.of(ctx, 'cancel_appointment'),
          style: const TextStyle(color: accentRed, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${AppTranslate.of(ctx, 'cancel_appointment_confirm')} $doctorName?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppTranslate.of(ctx, 'no_keep')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accentRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                DummyData.cancelAppointment(id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppTranslate.tr('appointment_cancelled')),
                  backgroundColor: accentRed,
                ),
              );
            },
            child: Text(AppTranslate.of(ctx, 'yes_cancel')),
          ),
        ],
      ),
    );
  }

  void rescheduleAppointment(Map<String, dynamic> app) async {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);

    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: primaryGreen),
          ),
          child: child!,
        );
      },
    );

    if (date == null || !mounted) return;
    selectedDate = date;

    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: primaryGreen),
          ),
          child: child!,
        );
      },
    );

    if (time == null || !mounted) return;

    final formattedDate =
        '${selectedDate.day.toString().padLeft(2, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.year}';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final fromStr = '${hour.toString().padLeft(2, '0')}:$minute $period';
    final toHour = (hour % 12) + 1;
    final toStr = '${toHour.toString().padLeft(2, '0')}:$minute $period';

    setState(() {
      DummyData.rescheduleAppointment(app['id'], formattedDate, fromStr, toStr);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${AppTranslate.tr('rescheduled_to')} $formattedDate ($fromStr)',
        ),
        backgroundColor: primaryGreen,
      ),
    );
  }

  void deleteAppointment(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppTranslate.of(ctx, 'delete_record'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(AppTranslate.of(ctx, 'delete_appointment_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppTranslate.of(ctx, 'cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[800],
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                DummyData.deleteAppointment(id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppTranslate.tr('record_deleted'))),
              );
            },
            child: Text(AppTranslate.of(ctx, 'delete')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = filteredAppointments;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'menu_my_appointments'),
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryGreen),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryGreen,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const bookingappointment()),
          );
          setState(() {});
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          AppTranslate.of(context, 'book_new'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: searchController,
                onChanged: (val) {
                  setState(() {
                    searchQuery = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: AppTranslate.of(
                    context,
                    'search_appointments_hint',
                  ),
                  prefixIcon: const Icon(Icons.search, color: primaryGreen),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            searchController.clear();
                            setState(() {
                              searchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
            ),

            // Status Tabs (All, Upcoming, Completed, Cancelled)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: ['All', 'Upcoming', 'Completed', 'Cancelled'].map((
                  status,
                ) {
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

            const SizedBox(height: 4),

            // Appointments List
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppTranslate.of(context, 'no_appointments_found'),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final app = list[index];
                        return appointmentCard(app);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget appointmentCard(Map<String, dynamic> app) {
    final status = app['status'] ?? 'Upcoming';
    Color statusBg;
    Color statusFg;

    if (status == 'Upcoming') {
      statusBg = Colors.green.shade50;
      statusFg = primaryGreen;
    } else if (status == 'Completed') {
      statusBg = Colors.blue.shade50;
      statusFg = Colors.blue.shade800;
    } else {
      statusBg = Colors.red.shade50;
      statusFg = accentRed;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Doctor info + status badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    app['doctorImage'] ?? '',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app['doctorName'] ?? 'Doctor',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        app['doctorSpecialization'] ?? '',
                        style: const TextStyle(
                          color: primaryGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Fee: \$${app['fee'] ?? 20}',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    AppTranslate.statusLabel(context, status),
                    style: TextStyle(
                      color: statusFg,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1),
            ),

            // Date & Time Row
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 18, color: primaryGreen),
                const SizedBox(width: 6),
                Text(
                  app['date'] ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.access_time, size: 18, color: primaryGreen),
                const SizedBox(width: 6),
                Text(
                  '${app['fromTime']} - ${app['toTime']}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            if (app['note'] != null && app['note'].toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${AppTranslate.of(context, 'note')}: ${app['note']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade800,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (status == 'Upcoming') ...[
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentRed,
                      side: const BorderSide(color: accentRed),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    onPressed: () =>
                        cancelAppointment(app['id'], app['doctorName']),
                    icon: const Icon(Icons.close, size: 16),
                    label: Text(AppTranslate.of(context, 'cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    onPressed: () => rescheduleAppointment(app),
                    icon: const Icon(Icons.edit_calendar, size: 16),
                    label: Text(AppTranslate.of(context, 'reschedule')),
                  ),
                ] else ...[
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.grey),
                    tooltip: AppTranslate.of(context, 'delete_record'),
                    onPressed: () => deleteAppointment(app['id']),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const bookingappointment(),
                        ),
                      );
                      setState(() {});
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(AppTranslate.of(context, 'rebook_doctor')),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
