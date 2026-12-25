import 'package:flutter/material.dart';

class DummyData {
  // User Profile
  static Map<String, dynamic> userProfile = {
    'name': 'Serey Panha',
    'email': 'panha@example.com',
    'phone': '+855 12 345 678',
    'gender': 'Male',
    'age': 25,
    'bloodGroup': 'O+',
    'address': 'House #3, Monivong Blvd, Phnom Penh, Cambodia',
    'emergencyContact': '+855 98 765 432',
  };

  // Doctors
  static List<Map<String, dynamic>> doctors = [
    {
      'id': 1,
      'name': 'Dr. John Smith',
      'specialization': 'Cardiologist',
      'departmentId': 1,
      'departmentName': 'Cardiology',
      'experience': '10 Years Experience',
      'rating': 4.9,
      'price': 25,
      'image': 'https://randomuser.me/api/portraits/men/32.jpg',
      'phone': '+855 12 111 222',
      'about': 'Expert in cardiovascular health, heart surgery, and preventive cardiology with over a decade of clinical excellence.',
      'shifts': ['Morning', 'Afternoon'],
      'availableDays': ['Mon', 'Wed', 'Fri'],
    },
    {
      'id': 2,
      'name': 'Dr. Sarah Johnson',
      'specialization': 'Dermatologist',
      'departmentId': 2,
      'departmentName': 'Dermatology',
      'experience': '8 Years Experience',
      'rating': 4.8,
      'price': 20,
      'image': 'https://randomuser.me/api/portraits/women/44.jpg',
      'phone': '+855 12 222 333',
      'about': 'Specializing in skincare treatments, acne management, laser surgery, and cosmetic dermatology.',
      'shifts': ['Morning', 'Evening'],
      'availableDays': ['Tue', 'Thu', 'Sat'],
    },
    {
      'id': 3,
      'name': 'Dr. Michael Brown',
      'specialization': 'Neurologist',
      'departmentId': 3,
      'departmentName': 'Neurology',
      'experience': '12 Years Experience',
      'rating': 4.7,
      'price': 30,
      'image': 'https://randomuser.me/api/portraits/men/46.jpg',
      'phone': '+855 12 333 444',
      'about': 'Senior Neurologist focusing on brain wellness, stroke management, migraines, and nerve disorders.',
      'shifts': ['Afternoon', 'Night'],
      'availableDays': ['Mon', 'Tue', 'Wed', 'Fri'],
    },
    {
      'id': 4,
      'name': 'Dr. Emily Davis',
      'specialization': 'Pediatrician',
      'departmentId': 4,
      'departmentName': 'Pediatrics',
      'experience': '6 Years Experience',
      'rating': 4.9,
      'price': 15,
      'image': 'https://randomuser.me/api/portraits/women/68.jpg',
      'phone': '+855 12 444 555',
      'about': 'Compassionate pediatrician dedicated to child development, newborn care, and pediatric medicine.',
      'shifts': ['Morning', 'Afternoon'],
      'availableDays': ['Mon', 'Wed', 'Thu', 'Sat'],
    },
    {
      'id': 5,
      'name': 'Dr. David Wilson',
      'specialization': 'Dentist',
      'departmentId': 5,
      'departmentName': 'Dentistry',
      'experience': '9 Years Experience',
      'rating': 4.6,
      'price': 18,
      'image': 'https://randomuser.me/api/portraits/men/75.jpg',
      'phone': '+855 12 555 666',
      'about': 'Expert dental surgeon offering teeth whitening, orthodontics, root canal therapy, and smile design.',
      'shifts': ['Afternoon', 'Evening'],
      'availableDays': ['Tue', 'Wed', 'Fri', 'Sat'],
    },
    {
      'id': 6,
      'name': 'Dr. Amanda Taylor',
      'specialization': 'Orthopedist',
      'departmentId': 6,
      'departmentName': 'Orthopedics',
      'experience': '11 Years Experience',
      'rating': 4.8,
      'price': 28,
      'image': 'https://randomuser.me/api/portraits/women/33.jpg',
      'phone': '+855 12 666 777',
      'about': 'Specializing in joint replacements, sports injuries, fracture management, and spine care.',
      'shifts': ['Morning', 'Night'],
      'availableDays': ['Mon', 'Thu', 'Fri'],
    },
  ];

  // Departments
  static List<Map<String, dynamic>> departments = [
    {
      'id': 1,
      'name': 'Cardiology',
      'icon': Icons.favorite,
      'description': 'Heart & Cardiovascular Care',
      'doctorCount': 4,
      'color': Colors.red,
    },
    {
      'id': 2,
      'name': 'Dermatology',
      'icon': Icons.clean_hands,
      'description': 'Skin, Hair & Nail Care',
      'doctorCount': 3,
      'color': Colors.orange,
    },
    {
      'id': 3,
      'name': 'Neurology',
      'icon': Icons.psychology,
      'description': 'Brain & Nervous System',
      'doctorCount': 3,
      'color': Colors.purple,
    },
    {
      'id': 4,
      'name': 'Pediatrics',
      'icon': Icons.child_care,
      'description': 'Child & Infant Health',
      'doctorCount': 5,
      'color': Colors.blue,
    },
    {
      'id': 5,
      'name': 'Dentistry',
      'icon': Icons.medical_services,
      'description': 'Dental & Oral Health',
      'doctorCount': 4,
      'color': Colors.teal,
    },
    {
      'id': 6,
      'name': 'Orthopedics',
      'icon': Icons.accessibility_new,
      'description': 'Bones & Joint Surgery',
      'doctorCount': 2,
      'color': Colors.green,
    },
    {
      'id': 7,
      'name': 'Ophthalmology',
      'icon': Icons.remove_red_eye,
      'description': 'Eye & Vision Care',
      'doctorCount': 3,
      'color': Colors.indigo,
    },
    {
      'id': 8,
      'name': 'General Medicine',
      'icon': Icons.local_hospital,
      'description': 'Comprehensive Primary Care',
      'doctorCount': 6,
      'color': Colors.amber,
    },
  ];

  // Appointments
  static List<Map<String, dynamic>> appointments = [
    {
      'id': 101,
      'doctorName': 'Dr. John Smith',
      'doctorSpecialization': 'Cardiologist',
      'doctorImage': 'https://randomuser.me/api/portraits/men/32.jpg',
      'date': '15-10-2025',
      'fromTime': '09:00 AM',
      'toTime': '09:30 AM',
      'shift': 'Morning',
      'status': 'Upcoming',
      'note': 'Routine cardiac checkup & blood pressure assessment.',
      'fee': 25,
      'department': 'Cardiology',
    },
    {
      'id': 102,
      'doctorName': 'Dr. Sarah Johnson',
      'doctorSpecialization': 'Dermatologist',
      'doctorImage': 'https://randomuser.me/api/portraits/women/44.jpg',
      'date': '20-10-2025',
      'fromTime': '02:00 PM',
      'toTime': '02:30 PM',
      'shift': 'Afternoon',
      'status': 'Upcoming',
      'note': 'Skin allergy consultation and prescription renewal.',
      'fee': 20,
      'department': 'Dermatology',
    },
    {
      'id': 103,
      'doctorName': 'Dr. Emily Davis',
      'doctorSpecialization': 'Pediatrician',
      'doctorImage': 'https://randomuser.me/api/portraits/women/68.jpg',
      'date': '05-09-2025',
      'fromTime': '10:00 AM',
      'toTime': '10:30 AM',
      'shift': 'Morning',
      'status': 'Completed',
      'note': 'Annual child growth and vaccination check.',
      'fee': 15,
      'department': 'Pediatrics',
    },
    {
      'id': 104,
      'doctorName': 'Dr. Michael Brown',
      'doctorSpecialization': 'Neurologist',
      'doctorImage': 'https://randomuser.me/api/portraits/men/46.jpg',
      'date': '01-08-2025',
      'fromTime': '04:00 PM',
      'toTime': '04:30 PM',
      'shift': 'Evening',
      'status': 'Cancelled',
      'note': 'Migraine evaluation appointment.',
      'fee': 30,
      'department': 'Neurology',
    },
  ];

  // Notifications
  static List<Map<String, dynamic>> notifications = [
    {
      'id': 1,
      'title': 'Appointment Confirmed',
      'message': 'Your appointment with Dr. John Smith is scheduled for 15-10-2025 at 09:00 AM.',
      'time': '10 mins ago',
      'isRead': false,
      'type': 'appointment',
      'icon': Icons.calendar_today,
    },
    {
      'id': 2,
      'title': 'Prescription Added',
      'message': 'Dr. Sarah Johnson added a new medical prescription to your records.',
      'time': '2 hours ago',
      'isRead': false,
      'type': 'medical',
      'icon': Icons.description,
    },
    {
      'id': 3,
      'title': 'Appointment Reminder',
      'message': 'Don\'t forget your upcoming doctor visit tomorrow at 02:00 PM.',
      'time': '1 day ago',
      'isRead': true,
      'type': 'reminder',
      'icon': Icons.alarm,
    },
    {
      'id': 4,
      'title': 'System Update',
      'message': 'Welcome to Doctor Appointment app! We offer 24/7 healthcare services.',
      'time': '3 days ago',
      'isRead': true,
      'type': 'system',
      'icon': Icons.info,
    },
  ];

  // Medical Records
  static List<Map<String, dynamic>> medicalRecords = [
    {
      'id': 1,
      'title': 'Blood Test & Lipid Profile',
      'doctorName': 'Dr. John Smith',
      'date': '10-09-2025',
      'category': 'Lab Report',
      'fileSize': '2.4 MB',
      'notes': 'Normal cholesterol levels, fasting glucose 92 mg/dL.',
    },
    {
      'id': 2,
      'title': 'Dermatology Prescription',
      'doctorName': 'Dr. Sarah Johnson',
      'date': '15-08-2025',
      'category': 'Prescription',
      'fileSize': '1.1 MB',
      'notes': 'Topical cream twice daily for 14 days.',
    },
    {
      'id': 3,
      'title': 'Chest X-Ray Examination',
      'doctorName': 'Dr. Michael Brown',
      'date': '02-07-2025',
      'category': 'X-Ray',
      'fileSize': '5.8 MB',
      'notes': 'Clear lung fields, normal cardiac size.',
    },
    {
      'id': 4,
      'title': 'Post-Op Progress Consultation',
      'doctorName': 'Dr. Amanda Taylor',
      'date': '20-05-2025',
      'category': 'Doctor Note',
      'fileSize': '850 KB',
      'notes': 'Joint movement improving. Advised physical therapy 3x/week.',
    },
  ];

  // Chat Conversations
  static List<Map<String, dynamic>> messages = [
    {
      'id': 1,
      'doctorId': 1,
      'doctorName': 'Dr. John Smith',
      'doctorSpecialization': 'Cardiologist',
      'doctorImage': 'https://randomuser.me/api/portraits/men/32.jpg',
      'lastMessage': 'Please remember to take your blood pressure reading before our session.',
      'time': '10:30 AM',
      'unreadCount': 1,
      'chatHistory': [
        {
          'sender': 'doctor',
          'text': 'Hello Serey, how are you feeling today?',
          'time': '10:25 AM',
        },
        {
          'sender': 'user',
          'text': 'Hello Doctor, I am feeling much better now. My chest pain has subsided.',
          'time': '10:28 AM',
        },
        {
          'sender': 'doctor',
          'text': 'Please remember to take your blood pressure reading before our session.',
          'time': '10:30 AM',
        },
      ],
    },
    {
      'id': 2,
      'doctorId': 2,
      'doctorName': 'Dr. Sarah Johnson',
      'doctorSpecialization': 'Dermatologist',
      'doctorImage': 'https://randomuser.me/api/portraits/women/44.jpg',
      'lastMessage': 'Your skin test results look good. Keep using the prescribed cream.',
      'time': 'Yesterday',
      'unreadCount': 0,
      'chatHistory': [
        {
          'sender': 'user',
          'text': 'Hi Dr. Sarah, should I apply the cream in the morning or night?',
          'time': 'Yesterday 3:00 PM',
        },
        {
          'sender': 'doctor',
          'text': 'Your skin test results look good. Keep using the prescribed cream.',
          'time': 'Yesterday 3:15 PM',
        },
      ],
    },
    {
      'id': 3,
      'doctorId': 4,
      'doctorName': 'Dr. Emily Davis',
      'doctorSpecialization': 'Pediatrician',
      'doctorImage': 'https://randomuser.me/api/portraits/women/68.jpg',
      'lastMessage': 'Thank you! See you at the clinic next week.',
      'time': '02 Oct',
      'unreadCount': 0,
      'chatHistory': [
        {
          'sender': 'user',
          'text': 'Thank you for the quick checkup today!',
          'time': '02 Oct 11:00 AM',
        },
        {
          'sender': 'doctor',
          'text': 'Thank you! See you at the clinic next week.',
          'time': '02 Oct 11:05 AM',
        },
      ],
    },
  ];

  // Helper Methods for Data Manipulation
  static void addAppointment(Map<String, dynamic> newAppointment) {
    appointments.insert(0, newAppointment);
  }

  static void cancelAppointment(int id) {
    for (var app in appointments) {
      if (app['id'] == id) {
        app['status'] = 'Cancelled';
        break;
      }
    }
  }

  static void rescheduleAppointment(int id, String newDate, String newFrom, String newTo) {
    for (var app in appointments) {
      if (app['id'] == id) {
        app['date'] = newDate;
        app['fromTime'] = newFrom;
        app['toTime'] = newTo;
        app['status'] = 'Upcoming';
        break;
      }
    }
  }

  static void deleteAppointment(int id) {
    appointments.removeWhere((app) => app['id'] == id);
  }

  static void addMedicalRecord(Map<String, dynamic> record) {
    medicalRecords.insert(0, record);
  }

  static void deleteMedicalRecord(int id) {
    medicalRecords.removeWhere((record) => record['id'] == id);
  }

  static void markNotificationRead(int id) {
    for (var n in notifications) {
      if (n['id'] == id) {
        n['isRead'] = true;
        break;
      }
    }
  }

  static void clearAllNotifications() {
    notifications.clear();
  }

  static int getUnreadNotificationCount() {
    return notifications.where((n) => n['isRead'] == false).length;
  }
}
