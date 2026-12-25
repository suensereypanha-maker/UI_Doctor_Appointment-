import 'package:flutter/material.dart';
import 'package:assflutter/component/appointment_history.dart';
import 'package:assflutter/component/available_time.dart';
import 'package:assflutter/component/bookingappointment.dart';
import 'package:assflutter/component/departments.dart';
import 'package:assflutter/component/doctor.dart';
import 'package:assflutter/component/medical_records.dart';
import 'package:assflutter/component/messages.dart';
import 'package:assflutter/component/my_appointments.dart';
import 'package:assflutter/component/notifications.dart';
import 'package:assflutter/component/profile.dart';
import 'package:assflutter/component/settings.dart';
import 'package:assflutter/data/dummy_data.dart';

class home extends StatefulWidget {
  const home({super.key});

  @override
  State<home> createState() => _homeState();
}

final List<String> shifts = ['Morning', 'Afternoon', 'Evening', 'Night'];

final List<String> menu = [
  'Book Appointment',
  'My Appointments',
  'Doctors',
  'Departments',
  'Available Time',
  'Appointment History',
  'Notifications',
  'Medical Records',
  'Settings',
];

final List<IconData> logo = [
  Icons.calendar_month,
  Icons.event_note,
  Icons.medical_services,
  Icons.local_hospital,
  Icons.access_time,
  Icons.history,
  Icons.notifications,
  Icons.medical_information,
  Icons.settings,
];

class _homeState extends State<home> {
  int selectedIndex = 0;

  void openMenuScreen(int index) async {
    Widget targetScreen;
    switch (index) {
      case 0:
        targetScreen = const bookingappointment();
        break;
      case 1:
        targetScreen = const MyAppointments();
        break;
      case 2:
        targetScreen = const doctor();
        break;
      case 3:
        targetScreen = const DepartmentsScreen();
        break;
      case 4:
        targetScreen = const AvailableTimeScreen();
        break;
      case 5:
        targetScreen = const AppointmentHistoryScreen();
        break;
      case 6:
        targetScreen = const NotificationsScreen();
        break;
      case 7:
        targetScreen = const MedicalRecordsScreen();
        break;
      case 8:
        targetScreen = const SettingsScreen();
        break;
      default:
        targetScreen = const bookingappointment();
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => targetScreen),
    );
    setState(() {});
  }

  Widget buildHomeDashboard() {
    return Column(
      children: [
        // Green Welcome Header
        Container(
          width: double.infinity,
          height: 200,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.green[900],
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(35),
              bottomRight: Radius.circular(35),
            ),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Welcome to",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    Text(
                      "Doctor Appointment",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 5),
                        Text(
                          "24 Hours Service",
                          style: TextStyle(fontSize: 13, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Image.asset(
                'assets/img/gdoctor.png',
                width: 140,
                fit: BoxFit.cover,
              ),
            ],
          ),
        ),

        // Shift Section Header
        const Padding(
          padding: EdgeInsets.only(left: 10, top: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Shift",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        // Shift List (Horizontal ListView)
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: shifts.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AvailableTimeScreen(
                        initialShift: shifts[index],
                      ),
                    ),
                  );
                  setState(() {});
                },
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.green[900],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.access_time, color: Colors.white),
                        const SizedBox(width: 5),
                        Text(
                          shifts[index],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // 3x3 Grid Menu
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(9),
            itemCount: menu.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => openMenuScreen(index),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      right: index % 3 != 2
                          ? const BorderSide(color: Colors.grey, width: 1)
                          : BorderSide.none,
                      bottom: index < 6
                          ? const BorderSide(color: Colors.grey, width: 1)
                          : BorderSide.none,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(logo[index], size: 30, color: Colors.green[900]),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          menu[index],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = DummyData.getUnreadNotificationCount();

    Widget bodyWidget;
    switch (selectedIndex) {
      case 0:
        bodyWidget = buildHomeDashboard();
        break;
      case 1:
        bodyWidget = const MyAppointments();
        break;
      case 2:
        bodyWidget = const MessagesScreen();
        break;
      case 3:
        bodyWidget = const ProfileScreen();
        break;
      default:
        bodyWidget = buildHomeDashboard();
    }

    return Scaffold(
      appBar: selectedIndex == 0
          ? AppBar(
              backgroundColor: Colors.green[900],
              leading: const Icon(Icons.location_on, size: 25, color: Colors.green),
              titleSpacing: 0,
              title: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Phnom Penh\n',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: 'ផ្ទះលេខ ៣ មហាវិថីព្រះមុនីវង្ស សង្កាត់ស្រះចក',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                    setState(() {});
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14.0),
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        const Icon(Icons.notifications, size: 28, color: Colors.green),
                        if (unreadCount > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : null,
      body: bodyWidget,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.green[900],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home, size: 30),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month, size: 30),
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble, size: 30),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person, size: 30),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
