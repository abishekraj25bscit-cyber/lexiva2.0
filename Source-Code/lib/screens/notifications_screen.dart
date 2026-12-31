import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_NotificationItem> _items = [
    _NotificationItem(
      title: 'Welcome to LEXIVA',
      body: 'Your workspace is set up and ready to use.',
      time: 'Just now',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.primary,
      unread: true,
    ),
    _NotificationItem(
      title: 'Theme Synced',
      body: 'Light and dark Material 3 palettes are active.',
      time: '10m ago',
      icon: Icons.palette_rounded,
      color: AppColors.secondary,
      unread: true,
    ),
    _NotificationItem(
      title: 'Security Check Passed',
      body: 'Your authentication flow is ready.',
      time: '1h ago',
      icon: Icons.verified_user_rounded,
      color: AppColors.success,
      unread: false,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (final item in _items) {
        item.unread = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasUnread = _items.any((item) => item.unread);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: _items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = _items[index];
            return Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: item.color, size: 22),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight:
                              item.unread ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${item.body} • ${item.time}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                onTap: () => setState(() => item.unread = false),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationItem {
  _NotificationItem({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    required this.unread,
  });

  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color color;
  bool unread;
}
