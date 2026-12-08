import 'package:flutter/material.dart';
import '../../models/app_notification.dart';
import '../../models/user_model.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/one_dark_card.dart';

class StudentNotificationsScreen extends StatefulWidget {
  final AppUser studentUser;

  const StudentNotificationsScreen({super.key, required this.studentUser});

  @override
  State<StudentNotificationsScreen> createState() => _StudentNotificationsScreenState();
}

class _StudentNotificationsScreenState extends State<StudentNotificationsScreen> {
  final AppRepository _repo = AppRepository();
  List<AppNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    setState(() {
      _notifications = _repo.getNotificationsForUser(widget.studentUser.uid);
    });
  }

  Future<void> _markAllRead() async {
    await _repo.markAllNotificationsAsRead(widget.studentUser.uid);
    _loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NOTIFICATIONS'),
        actions: [
          if (_notifications.any((n) => !n.lue))
            TextButton.icon(
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all, size: 16, color: OneDarkColors.blue),
              label: const Text('Tout marquer lu'),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? const Center(
              child: Text('Aucune notification pour le moment.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notif = _notifications[index];

                IconData notifIcon = Icons.notifications;
                Color iconColor = OneDarkColors.blue;

                if (notif.type == 'ABSENCE') {
                  notifIcon = Icons.warning_amber;
                  iconColor = OneDarkColors.red;
                } else if (notif.type == 'RECLAMATION_ACCEPTED') {
                  notifIcon = Icons.check_circle;
                  iconColor = OneDarkColors.green;
                } else if (notif.type == 'RECLAMATION_REFUSED') {
                  notifIcon = Icons.cancel;
                  iconColor = OneDarkColors.red;
                }

                return OneDarkCard(
                  backgroundColor: notif.lue
                      ? (isDark ? OneDarkColors.darkCard : OneDarkColors.lightSurface)
                      : OneDarkColors.blue.withOpacity(0.1),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: iconColor.withOpacity(0.15),
                      child: Icon(notifIcon, color: iconColor, size: 22),
                    ),
                    title: Text(
                      notif.message,
                      style: TextStyle(
                        fontWeight: notif.lue ? FontWeight.normal : FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        'Le ${notif.dateCreation.day}/${notif.dateCreation.month}/${notif.dateCreation.year} à ${notif.dateCreation.hour}h${notif.dateCreation.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? OneDarkColors.darkTextMuted : OneDarkColors.lightTextMuted,
                        ),
                      ),
                    ),
                    onTap: () async {
                      await _repo.markNotificationAsRead(notif.idNotification);
                      _loadNotifications();
                    },
                  ),
                );
              },
            ),
    );
  }
}
