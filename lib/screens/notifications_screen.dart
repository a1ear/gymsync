import 'package:flutter/material.dart';

import '../data/common_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// In-app notifications (new workouts, answers, finished workouts, feedback).
/// Opening the screen marks them read.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _repo = CommonRepository();

  Future<List<AppNotification>> _load() async {
    final items = await _repo.notifications();
    final unread = [for (final n in items) if (n.readAt == null) n.id];
    if (unread.isNotEmpty) await _repo.markRead(unread);
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: AsyncList<AppNotification>(
        load: _load,
        emptyText: 'No notifications yet.',
        itemBuilder: (context, n, _) => Card(
          child: ListTile(
            leading: Icon(
              n.readAt == null ? Icons.circle : Icons.circle_outlined,
              size: 12,
              color: Theme.of(context).colorScheme.primary,
              semanticLabel: n.readAt == null ? 'Unread' : 'Read',
            ),
            title: Text(n.title, style: TextStyle(fontWeight: n.readAt == null ? FontWeight.w600 : null)),
            subtitle: Text([if (n.body != null) n.body!, dateFmt.format(n.createdAt.toLocal())].join('\n')),
            isThreeLine: n.body != null,
          ),
        ),
      ),
    );
  }
}

/// Bell icon with an unread badge. Re-counts when returning from the list.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  late Future<int> _count = CommonRepository().unreadCount();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _count,
      builder: (context, snap) {
        final n = snap.data ?? 0;
        return IconButton(
          tooltip: n == 0 ? 'Notifications' : '$n unread notifications',
          icon: Badge(isLabelVisible: n > 0, label: Text('$n'), child: const Icon(Icons.notifications_outlined)),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
            if (mounted) setState(() { _count = CommonRepository().unreadCount(); });
          },
        );
      },
    );
  }
}
