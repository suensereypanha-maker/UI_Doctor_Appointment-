import 'package:flutter/material.dart';
import 'package:assflutter/data/dummy_data.dart';
import 'package:assflutter/translate/app_translate.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);

  String selectedFilter = 'All';

  List<Map<String, dynamic>> get filteredNotifications {
    return DummyData.notifications.where((n) {
      if (selectedFilter == 'Unread') return n['isRead'] == false;
      if (selectedFilter == 'Appointments')
        return n['type'] == 'appointment' || n['type'] == 'reminder';
      if (selectedFilter == 'System') return n['type'] == 'system';
      return true;
    }).toList();
  }

  void markAllRead() {
    setState(() {
      for (var n in DummyData.notifications) {
        n['isRead'] = true;
      }
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(AppTranslate.tr('all_marked_read'))));
  }

  void clearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppTranslate.of(ctx, 'clear_notifications')),
        content: Text(AppTranslate.of(ctx, 'clear_notifications_confirm')),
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
                DummyData.clearAllNotifications();
              });
            },
            child: Text(AppTranslate.of(ctx, 'clear_all')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = filteredNotifications;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          AppTranslate.of(context, 'notifications'),
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryGreen),
        actions: [
          if (DummyData.notifications.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'read') markAllRead();
                if (val == 'clear') clearAll();
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'read',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.mark_chat_read,
                        color: primaryGreen,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(AppTranslate.of(ctx, 'mark_all_read')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'clear',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_sweep,
                        color: Colors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(AppTranslate.of(ctx, 'clear_all')),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Pills
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Unread', 'Appointments', 'System'].map((
                    filter,
                  ) {
                    final isSelected = selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(
                          AppTranslate.notificationFilterLabel(context, filter),
                        ),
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
                              selectedFilter = filter;
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppTranslate.of(context, 'no_notifications'),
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
                        final bool isRead = item['isRead'] ?? false;

                        return Card(
                          elevation: isRead ? 0.5 : 2,
                          margin: const EdgeInsets.only(bottom: 10),
                          color: isRead
                              ? Colors.white
                              : Colors.green.shade50.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isRead
                                  ? Colors.grey.shade200
                                  : primaryGreen.withValues(alpha: 0.3),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: isRead
                                  ? Colors.grey.shade200
                                  : primaryGreen.withValues(alpha: 0.15),
                              child: Icon(
                                item['icon'] as IconData? ??
                                    Icons.notifications,
                                color: isRead
                                    ? Colors.grey.shade600
                                    : primaryGreen,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['title'] ?? '',
                                    style: TextStyle(
                                      fontWeight: isRead
                                          ? FontWeight.w600
                                          : FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                if (!isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  item['message'] ?? '',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item['time'] ?? '',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              setState(() {
                                item['isRead'] = true;
                              });
                            },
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
