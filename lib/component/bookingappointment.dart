import 'package:flutter/material.dart';

class bookingappointment extends StatefulWidget {
  const bookingappointment({super.key});

  @override
  State<bookingappointment> createState() => _bookingappointmentState();
}

class _bookingappointmentState extends State<bookingappointment> {
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color accentRed = Color(0xFFEF5350);
  static const Color lightGrey = Color(0xFFF0F1F2);

  late DateTime selectedDate;
  late DateTime focusedMonth;

  TimeOfDay fromTime = const TimeOfDay(hour: 1, minute: 0);
  TimeOfDay toTime = const TimeOfDay(hour: 2, minute: 0);

  /// `true` when editing From Time, `false` when editing To Time
  bool isSelectingFrom = true;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late FixedExtentScrollController _periodController;

  final TextEditingController noteController = TextEditingController();

  static const List<String> _monthNames = [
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

  static const List<String> _weekDays = [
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

    _hourController = FixedExtentScrollController();
    _minuteController = FixedExtentScrollController();
    _periodController = FixedExtentScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncWheelsToTime(fromTime, animate: false);
    });
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
    noteController.dispose();
    super.dispose();
  }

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

  void _syncWheelsToTime(TimeOfDay time, {bool animate = true}) {
    final hourIndex = (time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod) - 1;
    final minuteIndex = time.minute;
    final periodIndex = time.period == DayPeriod.am ? 0 : 1;

    if (animate) {
      _hourController.animateToItem(
        hourIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      _minuteController.animateToItem(
        minuteIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      _periodController.animateToItem(
        periodIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      if (_hourController.hasClients) _hourController.jumpToItem(hourIndex);
      if (_minuteController.hasClients) {
        _minuteController.jumpToItem(minuteIndex);
      }
      if (_periodController.hasClients) {
        _periodController.jumpToItem(periodIndex);
      }
    }
  }

  void _onWheelChanged() {
    if (!_hourController.hasClients ||
        !_minuteController.hasClients ||
        !_periodController.hasClients) {
      return;
    }

    final selectedHour12 = (_hourController.selectedItem % 12) + 1;
    final selectedMinute = _minuteController.selectedItem % 60;
    final isPm = (_periodController.selectedItem % 2) == 1;

    int hour24;
    if (isPm) {
      hour24 = selectedHour12 == 12 ? 12 : selectedHour12 + 12;
    } else {
      hour24 = selectedHour12 == 12 ? 0 : selectedHour12;
    }

    final updated = TimeOfDay(hour: hour24, minute: selectedMinute);

    setState(() {
      if (isSelectingFrom) {
        fromTime = updated;
      } else {
        toTime = updated;
      }
    });
  }

  void _switchTimeTarget(bool selectFrom) {
    if (isSelectingFrom == selectFrom) return;
    setState(() {
      isSelectingFrom = selectFrom;
    });
    _syncWheelsToTime(selectFrom ? fromTime : toTime);
  }

  void confirmBooking() {
    final fromMinutes = fromTime.hour * 60 + fromTime.minute;
    final toMinutes = toTime.hour * 60 + toTime.minute;

    if (toMinutes <= fromMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time.'),
        ),
      );
      return;
    }

    final note = noteController.text.trim();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Appointment'),
        content: Text(
          'Date: ${formatDate(selectedDate)}\n'
              'From: ${formatTime12Hour(fromTime)}\n'
              'To: ${formatTime12Hour(toTime)}\n'
              'Note: ${note.isEmpty ? "No note" : note}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Appointment details confirmed!'),
                ),
              );
              // TODO: Save appointment to Firebase.
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Appointment Date & Time',
          style: TextStyle(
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
              // 1. Custom Inline Calendar (Image 2)
              _buildInlineCalendar(),

              const SizedBox(height: 24),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 20),

              // 2. Date, From Time, To Time Summary List (Image 1 Top)
              _buildStatusRow(
                icon: Icons.calendar_today,
                iconColor: primaryGreen,
                label: 'Date',
                value: formatDate(selectedDate),
                valueColor: primaryGreen,
              ),
              const SizedBox(height: 18),
              _buildStatusRow(
                icon: Icons.access_time_filled,
                iconColor: primaryGreen,
                label: 'From Time',
                value: formatTime12Hour(fromTime),
                valueColor: primaryGreen,
                onTap: () => _switchTimeTarget(true),
              ),
              const SizedBox(height: 18),
              _buildStatusRow(
                icon: Icons.access_time_filled,
                iconColor: accentRed,
                label: 'To Time',
                value: formatTime12Hour(toTime),
                valueColor: accentRed,
                onTap: () => _switchTimeTarget(false),
              ),

              const SizedBox(height: 24),

              // 3. Pill Toggle Buttons: From Time / To Time (Image 1 Middle)
              Row(
                children: [
                  Expanded(
                    child: _buildTogglePill(
                      label: 'From Time',
                      isActive: isSelectingFrom,
                      onTap: () => _switchTimeTarget(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTogglePill(
                      label: 'To Time',
                      isActive: !isSelectingFrom,
                      onTap: () => _switchTimeTarget(false),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 4. Custom 3-Column Scroll Wheel Time Picker (Image 1 Bottom)
              _buildWheelTimePicker(),

              const SizedBox(height: 28),

              // 5. Additional Note
              const Text(
                'Additional Note',
                style: TextStyle(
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
                  hintText:
                  'Describe your symptoms or tell the doctor something...',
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

              // 6. Confirm Button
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
                  child: const Text(
                    'Confirm Appointment',
                    style: TextStyle(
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

  /// Inline Monthly Calendar matching the second screenshot
  Widget _buildInlineCalendar() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final maxDate = today.add(const Duration(days: 90));

    final daysInMonth =
    DateUtils.getDaysInMonth(focusedMonth.year, focusedMonth.month);
    final firstWeekday =
        DateTime(focusedMonth.year, focusedMonth.month, 1).weekday; // Mon = 1
    final leadingEmptyCells = firstWeekday - 1;

    final canGoPrev = focusedMonth.year > today.year ||
        (focusedMonth.year == today.year && focusedMonth.month > today.month);
    final canGoNext = focusedMonth.year < maxDate.year ||
        (focusedMonth.year == maxDate.year &&
            focusedMonth.month < maxDate.month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month Header + Chevrons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.chevron_left,
                    color: canGoPrev ? primaryGreen : Colors.grey.shade300,
                  ),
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
                ),
                IconButton(
                  icon: Icon(
                    Icons.chevron_right,
                    color: canGoNext ? primaryGreen : Colors.grey.shade300,
                  ),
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
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Weekday Labels (Mon - Sun)
        Row(
          children: _weekDays
              .map(
                (day) => Expanded(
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
            ),
          )
              .toList(),
        ),
        const SizedBox(height: 10),

        // Calendar Day Grid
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
            final cellDate =
            DateTime(focusedMonth.year, focusedMonth.month, dayNumber);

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
                      fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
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

        // Selected Date Footer Text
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

  /// Vertical Status Row matching Date / From Time / To Time in Image 1
  Widget _buildStatusRow({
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
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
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

  /// Pill Toggle Button matching From Time / To Time buttons in Image 1
  Widget _buildTogglePill({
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
          border: Border.all(
            color: primaryGreen,
            width: 1.4,
          ),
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

  /// 3-Column Scroll Wheel Time Picker matching bottom of Image 1
  Widget _buildWheelTimePicker() {
    final activeTime = isSelectingFrom ? fromTime : toTime;
    final activeHourIndex =
        (activeTime.hourOfPeriod == 0 ? 12 : activeTime.hourOfPeriod) - 1;
    final activeMinuteIndex = activeTime.minute;
    final activePeriodIndex = activeTime.period == DayPeriod.am ? 0 : 1;

    return SizedBox(
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Grey highlight boxes behind the center row
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              children: [
                Expanded(child: _wheelHighlightBox()),
                const SizedBox(
                  width: 24,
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
                Expanded(child: _wheelHighlightBox()),
                const SizedBox(width: 14),
                Expanded(child: _wheelHighlightBox()),
              ],
            ),
          ),

          // Scrollable Wheels
          Row(
            children: [
              // Hours (01 - 12)
              Expanded(
                child: _buildSingleWheel(
                  controller: _hourController,
                  itemCount: 12,
                  selectedIndex: activeHourIndex,
                  labelBuilder: (i) => (i + 1).toString().padLeft(2, '0'),
                ),
              ),
              const SizedBox(width: 24),
              // Minutes (00 - 59)
              Expanded(
                child: _buildSingleWheel(
                  controller: _minuteController,
                  itemCount: 60,
                  selectedIndex: activeMinuteIndex,
                  labelBuilder: (i) => i.toString().padLeft(2, '0'),
                ),
              ),
              const SizedBox(width: 14),
              // Period (AM / PM)
              Expanded(
                child: _buildSingleWheel(
                  controller: _periodController,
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

  Widget _wheelHighlightBox() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBEB),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildSingleWheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required int selectedIndex,
    required String Function(int) labelBuilder,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 44,
        perspective: 0.004,
        diameterRatio: 1.6,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (_) => _onWheelChanged(),
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: itemCount,
          builder: (context, index) {
            final isSelected = index == selectedIndex;
            return Container(
              height: 44,
              alignment: Alignment.center,
              child: Text(
                labelBuilder(index),
                style: TextStyle(
                  fontSize: isSelected ? 20 : 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.grey.shade500,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}