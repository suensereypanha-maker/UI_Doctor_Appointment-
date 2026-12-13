import 'package:assflutter/component/bookingappointment.dart';
import 'package:assflutter/component/doctor.dart';
import 'package:flutter/material.dart';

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
var selectedIndex = 0;

class _homeState extends State<home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[900],
        leading: Icon(Icons.location_on, size: 25, color: Colors.green),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: RichText(
            text: const TextSpan(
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
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: Stack(
              children: [
                Icon(Icons.notifications, size: 25, color: Colors.green),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(Icons.circle, color: Colors.red, size: 10),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 200,
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.green[900],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
            ),
            child: Row(
              children: [
                Expanded(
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

          // SHIFT LIST
          SizedBox(
            height: 50,

            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: shifts.length,

              itemBuilder: (context, index) {
                return Container(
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
                );
              },
            ),
          ),

          const SizedBox(height: 20),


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


                  onTap: () {
                    if(index ==0){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>const bookingappointment()));
                    }
                    if(index ==2){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>const doctor()));
                    }

                  },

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
      ),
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
