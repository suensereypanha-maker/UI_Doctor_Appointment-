import 'package:flutter/material.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class bookingappointment extends StatefulWidget {
  final Map<String, dynamic>? selectedDoctor;

  const bookingappointment({super.key, this.selectedDoctor});

  @override
  State<bookingappointment> createState() => _bookingappointmentState();
}

class _bookingappointmentState extends State<bookingappointment> {
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color accentRed = Color(0xFFEF5350);
  static const Color lightGrey = Color(0xFFF0F1F2);

  late DateTime selectedDate;
  late DateTime focusedMonth;

  // Default appointment time
  TimeOfDay fromTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay toTime = const TimeOfDay(hour: 9, minute: 30);

  bool isSelectingFrom = true;

  // Prevent wheel callbacks while programmatically changing time.
  bool isSyncingWheels = false;
  int syncVersion = 0;

  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;
  late FixedExtentScrollController periodController;

  final TextEditingController noteController = TextEditingController();

  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    selectedDate = DateTime(now.year, now.month, now.day);
    focusedMonth = DateTime(now.year, now.month, 1);

    hourController = FixedExtentScrollController(initialItem: 8);
    minuteController = FixedExtentScrollController(initialItem: 0);
    periodController = FixedExtentScrollController(initialItem: 0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        syncWheelsToTime(fromTime, animate: false);
      }
    });
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    periodController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // DATE AND TIME FORMATTING
  // --------------------------------------------------

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
  }

  String formatTime12Hour(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  int timeToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  // --------------------------------------------------
  // TIME WHEEL SYNCHRONIZATION
  // --------------------------------------------------

  void syncWheelsToTime(TimeOfDay time, {bool animate = true}) {
    final hourIndex = (time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod) - 1;
    final minuteIndex = time.minute;
    final periodIndex = time.period == DayPeriod.am ? 0 : 1;

    isSyncingWheels = true;
    final currentVersion = ++syncVersion;

    if (animate) {
      hourController.animateToItem(
        hourIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );

      minuteController.animateToItem(
        minuteIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );

      periodController.animateToItem(
        periodIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );

      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted || currentVersion != syncVersion) return;
        isSyncingWheels = false;
      });
    } else {
      if (hourController.hasClients) {
        hourController.jumpToItem(hourIndex);
      }
      if (minuteController.hasClients) {
        minuteController.jumpToItem(minuteIndex);
      }
      if (periodController.hasClients) {
        periodController.jumpToItem(periodIndex);
      }
      isSyncingWheels = false;
    }
  }

  // Convert wheel positions into TimeOfDay.
  TimeOfDay getTimeFromWheels() {
    final hour12 = (hourController.selectedItem % 12) + 1;
    final minute = minuteController.selectedItem % 60;
    final isPm = periodController.selectedItem % 2 == 1;

    int hour24;
    if (isPm) {
      hour24 = hour12 == 12 ? 12 : hour12 + 12;
    } else {
      hour24 = hour12 == 12 ? 0 : hour12;
    }

    return TimeOfDay(hour: hour24, minute: minute);
  }

  // Called when the user scrolls any wheel.
  void onWheelChanged(int index) {
    if (isSyncingWheels || !mounted) return;

    if (!hourController.hasClients ||
        !minuteController.hasClients ||
        !periodController.hasClients) {
      return;
    }

    final updatedTime = getTimeFromWheels();

    setState(() {
      if (isSelectingFrom) {
        fromTime = updatedTime;
      } else {
        toTime = updatedTime;
      }
    });
  }

  // Switch between From Time and To Time.
  void switchTimeTarget(bool selectFrom) {
    if (isSelectingFrom == selectFrom) return;

    setState(() {
      isSelectingFrom = selectFrom;
    });

    final selectedTime = selectFrom ? fromTime : toTime;
    syncWheelsToTime(selectedTime);
  }

  // --------------------------------------------------
  // CONFIRM APPOINTMENT
  // --------------------------------------------------

  void confirmBooking() {
    final fromMinutes = timeToMinutes(fromTime);
    final toMinutes = timeToMinutes(toTime);

    if (toMinutes <= fromMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslate.tr('end_time_error')),
          backgroundColor: accentRed,
        ),
      );
      return;
    }

    final note = noteController.text.trim();
    final docName = widget.selectedDoctor?['name'] ?? 'Dr. John Smith';
    final docSpec = widget.selectedDoctor?['specialization'] ?? 'Cardiologist';
    final docImage =
        widget.selectedDoctor?['image'] ??
        'https://randomuser.me/api/portraits/men/32.jpg';
    final docFee = widget.selectedDoctor?['price'] ?? 25;
    final docDept = widget.selectedDoctor?['departmentName'] ?? 'Cardiology';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            AppTranslate.of(dialogContext, 'confirm_appointment'),
            style: const TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            '${AppTranslate.of(dialogContext, 'doctor')}: $docName (${AppTranslate.specializationLabel(dialogContext, docSpec)})\n'
            '${AppTranslate.of(dialogContext, 'date')}: ${formatDate(selectedDate)}\n'
            '${AppTranslate.of(dialogContext, 'from_time')}: ${formatTime12Hour(fromTime)}\n'
            '${AppTranslate.of(dialogContext, 'to_time')}: ${formatTime12Hour(toTime)}\n'
            '${AppTranslate.of(dialogContext, 'fee')}: \$$docFee\n'
            '${AppTranslate.of(dialogContext, 'note')}: ${note.isEmpty ? AppTranslate.of(dialogContext, 'no_note') : note}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(AppTranslate.of(dialogContext, 'cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                // Add new appointment to dummy data store
                DummyData.addAppointment({
                  'id': DateTime.now().millisecondsSinceEpoch,
                  'doctorName': docName,
                  'doctorSpecialization': docSpec,
                  'doctorImage': docImage,
                  'date': formatDate(selectedDate),
                  'fromTime': formatTime12Hour(fromTime),
                  'toTime': formatTime12Hour(toTime),
                  'shift': fromTime.hour < 12
                      ? 'Morning'
                      : (fromTime.hour < 17 ? 'Afternoon' : 'Evening'),
                  'status': 'Upcoming',
                  'note': note,
                  'fee': docFee,
                  'department': docDept,
                });

                // Add notification
                DummyData.notifications.insert(0, {
                  'id': DateTime.now().millisecondsSinceEpoch,
                  'title': 'Appointment Booked',
                  'message':
                      'Your appointment with $docName is booked for ${formatDate(selectedDate)} at ${formatTime12Hour(fromTime)}.',
                  'time': 'Just now',
                  'isRead': false,
                  'type': 'appointment',
                  'icon': Icons.calendar_month,
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${AppTranslate.tr('appointment_confirmed_with')} $docName!',
                    ),
                    backgroundColor: primaryGreen,
                  ),
                );

                Navigator.pop(context);
              },
              child: Text(AppTranslate.of(dialogContext, 'confirm')),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final doc = widget.selectedDoctor;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'appointment_date_time'),
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryGreen),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selected Doctor Header Card if passed
              if (doc != null) ...[
                Card(
                  elevation: 1.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            doc['image'],
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) =>
                                const Icon(Icons.person, size: 50),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                '${AppTranslate.of(context, 'consultation_fee')}: \$${doc['price']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              buildInlineCalendar(),

              const SizedBox(height: 24),
              const Divider(color: Color(0xFFE5E7EB)),
              const SizedBox(height: 20),

              buildStatusRow(
                icon: Icons.calendar_today,
                iconColor: primaryGreen,
                label: AppTranslate.of(context, 'date'),
                value: formatDate(selectedDate),
                valueColor: primaryGreen,
              ),

              const SizedBox(height: 18),

              buildStatusRow(
                icon: Icons.access_time_filled,
                iconColor: primaryGreen,
                label: AppTranslate.of(context, 'from_time'),
                value: formatTime12Hour(fromTime),
                valueColor: primaryGreen,
                onTap: () => switchTimeTarget(true),
              ),

              const SizedBox(height: 18),

              buildStatusRow(
                icon: Icons.access_time_filled,
                iconColor: accentRed,
                label: AppTranslate.of(context, 'to_time'),
                value: formatTime12Hour(toTime),
                valueColor: accentRed,
                onTap: () => switchTimeTarget(false),
              ),

              const SizedBox(height: 24),

              // Time selection buttons
              Row(
                children: [
                  Expanded(
                    child: buildTogglePill(
                      label: AppTranslate.of(context, 'from_time'),
                      isActive: isSelectingFrom,
                      onTap: () => switchTimeTarget(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: buildTogglePill(
                      label: AppTranslate.of(context, 'to_time'),
                      isActive: !isSelectingFrom,
                      onTap: () => switchTimeTarget(false),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Improved time picker
              buildWheelTimePicker(),

              const SizedBox(height: 28),

              Text(
                AppTranslate.of(context, 'additional_note'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: noteController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: AppTranslate.of(context, 'note_hint'),
                  filled: true,
                  fillColor: lightGrey,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 55),
                    child: Icon(Icons.edit_note, color: primaryGreen),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: confirmBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppTranslate.of(context, 'confirm_appointment'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // INLINE CALENDAR
  // --------------------------------------------------

  Widget buildInlineCalendar() {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final maxDate = today.add(const Duration(days: 90));

    final daysInMonth = DateUtils.getDaysInMonth(
      focusedMonth.year,
      focusedMonth.month,
    );

    final firstWeekday = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    ).weekday;

    final leadingEmptyCells = firstWeekday - 1;

    final canGoPrev =
        focusedMonth.year > today.year ||
        (focusedMonth.year == today.year && focusedMonth.month > today.month);

    final canGoNext =
        focusedMonth.year < maxDate.year ||
        (focusedMonth.year == maxDate.year &&
            focusedMonth.month < maxDate.month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: canGoPrev
                      ? () {
                          setState(() {
                            focusedMonth = DateTime(
                              focusedMonth.year,
                              focusedMonth.month - 1,
                              1,
                            );
                          });
                        }
                      : null,
                  icon: const Icon(Icons.chevron_left),
                  color: primaryGreen,
                ),
                IconButton(
                  onPressed: canGoNext
                      ? () {
                          setState(() {
                            focusedMonth = DateTime(
                              focusedMonth.year,
                              focusedMonth.month + 1,
                              1,
                            );
                          });
                        }
                      : null,
                  icon: const Icon(Icons.chevron_right),
                  color: primaryGreen,
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: weekDays.map((day) {
            return Expanded(
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: leadingEmptyCells + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, index) {
            if (index < leadingEmptyCells) {
              return const SizedBox.shrink();
            }

            final dayNumber = index - leadingEmptyCells + 1;

            final cellDate = DateTime(
              focusedMonth.year,
              focusedMonth.month,
              dayNumber,
            );

            final isSelected = DateUtils.isSameDay(cellDate, selectedDate);

            final isDisabled =
                cellDate.isBefore(today) || cellDate.isAfter(maxDate);

            return GestureDetector(
              onTap: isDisabled
                  ? null
                  : () {
                      setState(() {
                        selectedDate = cellDate;
                      });
                    },
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isSelected ? primaryGreen : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$dayNumber',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? Colors.white
                          : isDisabled
                          ? Colors.grey.shade400
                          : Colors.black87,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 14),

        Text(
          'Selected Date: ${formatDate(selectedDate)}',
          style: const TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // STATUS ROW
  // --------------------------------------------------

  Widget buildStatusRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // TOGGLE BUTTON
  // --------------------------------------------------

  Widget buildTogglePill({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        decoration: BoxDecoration(
          color: isActive ? primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: primaryGreen, width: 1.4),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // IMPROVED TIME PICKER
  // --------------------------------------------------

  Widget buildWheelTimePicker() {
    final activeTime = isSelectingFrom ? fromTime : toTime;

    final activeHourIndex =
        (activeTime.hourOfPeriod == 0 ? 12 : activeTime.hourOfPeriod) - 1;

    final activeMinuteIndex = activeTime.minute;
    final activePeriodIndex = activeTime.period == DayPeriod.am ? 0 : 1;

    return Container(
      height: 150,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Highlight the actual center selection row.
          Positioned(
            left: 0,
            right: 0,
            top: 53,
            height: 44,
            child: Row(
              children: [
                Expanded(child: wheelHighlightBox()),
                const SizedBox(width: 20),
                Expanded(child: wheelHighlightBox()),
                const SizedBox(width: 12),
                Expanded(child: wheelHighlightBox()),
              ],
            ),
          ),

          Row(
            children: [
              // HOURS
              Expanded(
                child: buildSingleWheel(
                  controller: hourController,
                  itemCount: 12,
                  selectedIndex: activeHourIndex,
                  labelBuilder: (i) => (i + 1).toString().padLeft(2, '0'),
                ),
              ),
              const SizedBox(
                width: 20,
                child: Center(
                  child: Text(
                    ':',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),

              // MINUTES
              Expanded(
                child: buildSingleWheel(
                  controller: minuteController,
                  itemCount: 60,
                  selectedIndex: activeMinuteIndex,
                  labelBuilder: (i) => i.toString().padLeft(2, '0'),
                ),
              ),

              const SizedBox(width: 12),

              // AM / PM
              Expanded(
                child: buildSingleWheel(
                  controller: periodController,
                  itemCount: 2,
                  selectedIndex: activePeriodIndex,
                  labelBuilder: (i) => i == 0 ? 'AM' : 'PM',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget wheelHighlightBox() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBEB),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  // --------------------------------------------------
  // SINGLE SCROLL WHEEL
  // --------------------------------------------------

  Widget buildSingleWheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required int selectedIndex,
    required String Function(int) labelBuilder,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 44,
      perspective: 0.003,
      diameterRatio: 2.0,
      squeeze: 1.1,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onWheelChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (context, index) {
          final isSelected = index == selectedIndex;

          return Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 120),
              style: TextStyle(
                fontSize: isSelected ? 21 : 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black87 : Colors.grey.shade500,
              ),
              child: Text(labelBuilder(index)),
            ),
          );
        },
      ),
    );
  }
}
