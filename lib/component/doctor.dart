
import 'package:flutter/material.dart';

class doctor extends StatefulWidget {
  const doctor({super.key});

  @override
  State<doctor> createState() => _doctorState();
}

class _doctorState extends State<doctor> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  final TextEditingController searchController =
  TextEditingController();

  // Doctor data with network images
  final List<Map<String, dynamic>> doctors = [
    {
      'id': 1,
      'name': 'Dr. John Smith',
      'specialization': 'Cardiologist',
      'experience': '10 Years Experience',
      'rating': 4.9,
      'price': 25,
      'image':
      'https://randomuser.me/api/portraits/men/32.jpg',
    },
    {
      'id': 2,
      'name': 'Dr. Sarah Johnson',
      'specialization': 'Dermatologist',
      'experience': '8 Years Experience',
      'rating': 4.8,
      'price': 20,
      'image':
      'https://randomuser.me/api/portraits/women/44.jpg',
    },
    {
      'id': 3,
      'name': 'Dr. Michael Brown',
      'specialization': 'Neurologist',
      'experience': '12 Years Experience',
      'rating': 4.7,
      'price': 30,
      'image':
      'https://randomuser.me/api/portraits/men/46.jpg',
    },
    {
      'id': 4,
      'name': 'Dr. Emily Davis',
      'specialization': 'Pediatrician',
      'experience': '6 Years Experience',
      'rating': 4.9,
      'price': 15,
      'image':
      'https://randomuser.me/api/portraits/women/68.jpg',
    },
    {
      'id': 5,
      'name': 'Dr. David Wilson',
      'specialization': 'Dentist',
      'experience': '9 Years Experience',
      'rating': 4.6,
      'price': 18,
      'image':
      'https://randomuser.me/api/portraits/men/75.jpg',
    },
  ];

  List<Map<String, dynamic>> filteredDoctors = [];

  @override
  void initState() {
    super.initState();
    filteredDoctors = doctors;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void searchDoctor(String query) {
    setState(() {
      filteredDoctors = doctors.where((doctor) {
        final name = doctor['name'].toString().toLowerCase();
        final specialization =
        doctor['specialization'].toString().toLowerCase();

        return name.contains(query.toLowerCase()) ||
            specialization.contains(query.toLowerCase());
      }).toList();
    });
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
          'Our Doctors',
          style: TextStyle(
            color: primaryGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [

            // Search
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                onChanged: searchDoctor,
                decoration: InputDecoration(
                  hintText: 'Search doctor or specialization...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: primaryGreen,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF0F1F2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Doctor count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text(
                    'Available Doctors',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filteredDoctors.length} Doctors',
                    style: const TextStyle(
                      color: primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Doctor list
            Expanded(
              child: filteredDoctors.isEmpty
                  ? const Center(
                child: Text('No doctors found'),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: filteredDoctors.length,
                itemBuilder: (context, index) {
                  final item = filteredDoctors[index];

                  return doctorCard(item);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget doctorCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        children: [

          Row(
            children: [
              // Network image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item['image'],
                  width: 90,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 90,
                      height: 100,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.person,
                        size: 45,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 14),

              // Doctor information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      item['name'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      item['specialization'],
                      style: const TextStyle(
                        color: primaryGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      item['experience'],
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 17,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item['rating']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$${item['price']}',
                          style: const TextStyle(
                            color: primaryGreen,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Appointment button
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Selected ${item['name']}',
                    ),
                  ),
                );

                // TODO: Navigate to appointment booking page.
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Text(
                'Book Appointment',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
