import 'package:flutter/material.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  String selectedCategory = 'All';
  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredRecords {
    return DummyData.medicalRecords.where((record) {
      final matchesCategory =
          selectedCategory == 'All' || record['category'] == selectedCategory;
      final title = (record['title'] ?? '').toString().toLowerCase();
      final doctor = (record['doctorName'] ?? '').toString().toLowerCase();
      final matchesSearch =
          title.contains(searchQuery.toLowerCase()) ||
          doctor.contains(searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Lab Report':
        return Icons.biotech;
      case 'Prescription':
        return Icons.medication;
      case 'X-Ray':
        return Icons.camera;
      case 'Doctor Note':
      default:
        return Icons.description;
    }
  }

  void openAddRecordModal() {
    final titleCtrl = TextEditingController();
    final doctorCtrl = TextEditingController(text: 'Dr. John Smith');
    final notesCtrl = TextEditingController();
    String category = 'Lab Report';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      AppTranslate.of(context, 'add_medical_record'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: AppTranslate.of(context, 'record_title'),
                        hintText: AppTranslate.of(context, 'record_title_hint'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: InputDecoration(
                        labelText: AppTranslate.of(context, 'category'),
                        border: const OutlineInputBorder(),
                      ),
                      items:
                          ['Lab Report', 'Prescription', 'Doctor Note', 'X-Ray']
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    AppTranslate.categoryLabel(context, c),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            category = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: doctorCtrl,
                      decoration: InputDecoration(
                        labelText: AppTranslate.of(
                          context,
                          'doctor_clinic_name',
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: AppTranslate.of(context, 'notes_summary'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) return;

                          final now = DateTime.now();
                          final formattedDate =
                              '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

                          setState(() {
                            DummyData.addMedicalRecord({
                              'id': DateTime.now().millisecondsSinceEpoch,
                              'title': title,
                              'doctorName': doctorCtrl.text.trim(),
                              'date': formattedDate,
                              'category': category,
                              'fileSize': '1.5 MB',
                              'notes': notesCtrl.text.trim(),
                            });
                          });

                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppTranslate.tr('record_added')),
                              backgroundColor: primaryGreen,
                            ),
                          );
                        },
                        child: Text(
                          AppTranslate.of(context, 'save_record'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void viewRecordDetail(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          record['title'] ?? AppTranslate.of(ctx, 'medical_records'),
          style: const TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${AppTranslate.of(ctx, 'doctor')}: ${record['doctorName']}'),
            const SizedBox(height: 4),
            Text(
              '${AppTranslate.of(ctx, 'category')}: ${AppTranslate.categoryLabel(ctx, record['category'] ?? '')}',
            ),
            const SizedBox(height: 4),
            Text('${AppTranslate.of(ctx, 'date')}: ${record['date']}'),
            const SizedBox(height: 4),
            Text('${AppTranslate.of(ctx, 'file_size')}: ${record['fileSize']}'),
            const Divider(height: 20),
            Text(
              '${AppTranslate.of(ctx, 'notes')}:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              record['notes'] ?? AppTranslate.of(ctx, 'no_additional_notes'),
              style: TextStyle(color: Colors.grey.shade800),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppTranslate.of(ctx, 'close')),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${AppTranslate.tr('downloading')} ${record['title']}...',
                  ),
                  backgroundColor: primaryGreen,
                ),
              );
            },
            icon: const Icon(Icons.download, size: 16),
            label: Text(AppTranslate.of(ctx, 'download')),
          ),
        ],
      ),
    );
  }

  void deleteRecord(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppTranslate.of(ctx, 'delete_record')),
        content: Text(AppTranslate.of(ctx, 'delete_medical_record_confirm')),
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
              setState(() {
                DummyData.deleteMedicalRecord(id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppTranslate.tr('medical_record_deleted')),
                ),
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
    final list = filteredRecords;
    final categories = [
      'All',
      'Lab Report',
      'Prescription',
      'Doctor Note',
      'X-Ray',
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'medical_records'),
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
        onPressed: openAddRecordModal,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          AppTranslate.of(context, 'add_record'),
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
                  hintText: AppTranslate.of(context, 'search_records_hint'),
                  prefixIcon: const Icon(Icons.search, color: primaryGreen),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
            ),

            // Category Horizontal List
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: categories.map((cat) {
                  final isSelected = selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(AppTranslate.categoryLabel(context, cat)),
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
                            selectedCategory = cat;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 6),

            // Records List
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppTranslate.of(context, 'no_records_found'),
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
                        final record = list[index];

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: primaryGreen.withValues(
                                alpha: 0.15,
                              ),
                              child: Icon(
                                getCategoryIcon(record['category'] ?? ''),
                                color: primaryGreen,
                              ),
                            ),
                            title: Text(
                              record['title'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '${record['doctorName']} • ${record['date']}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${AppTranslate.of(context, 'category')}: ${AppTranslate.categoryLabel(context, record['category'] ?? '')} (${record['fileSize']})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: primaryGreen,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_red_eye_outlined,
                                    color: primaryGreen,
                                  ),
                                  onPressed: () => viewRecordDetail(record),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => deleteRecord(record['id']),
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
