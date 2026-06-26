import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:dwi_aulia_net/providers/notification_provider.dart';
import 'package:dwi_aulia_net/services/notification_service.dart';

class NotificationPanel extends StatelessWidget {
  const NotificationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final notifProvider = Provider.of<NotificationProvider>(context);
    final notifications = notifProvider.notifications;

    return Container(
      width: 360,
      constraints: const BoxConstraints(maxHeight: 480),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                const Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const Spacer(),
                if (notifications.isNotEmpty) ...[
                  TextButton(
                    onPressed: () => notifProvider.markAllAsRead(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                    ),
                    child: const Text(
                      'Tandai semua dibaca',
                      style: TextStyle(fontSize: 11, color: Color(0xFFE52D27)),
                    ),
                  ),
                  IconButton(
                    onPressed: () => notifProvider.clearAll(),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    tooltip: 'Hapus semua',
                    color: const Color(0xFF888888),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),

          // List notifikasi
          if (notifications.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 56,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada notifikasi',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: notifications.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 64),
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  return _NotificationItem(
                    notif: notif,
                    onTap: () => notifProvider.markAsRead(notif.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback onTap;

  const _NotificationItem({required this.notif, required this.onTap});

  Color get _iconBgColor {
    switch (notif.type) {
      case 'overdue':
        return const Color(0xFFFFEBEE);
      case 'due_soon':
        return const Color(0xFFFFF3E0);
      case 'payment_verified':
        return const Color(0xFFE8F5E9);
      case 'payment_rejected':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFE3F2FD);
    }
  }

  IconData get _icon {
    switch (notif.type) {
      case 'overdue':
        return Icons.error_outline_rounded;
      case 'due_soon':
        return Icons.access_time_rounded;
      case 'payment_verified':
        return Icons.check_circle_outline_rounded;
      case 'payment_rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color get _iconColor {
    switch (notif.type) {
      case 'overdue':
        return const Color(0xFFE52D27);
      case 'due_soon':
        return const Color(0xFFF57C00);
      case 'payment_verified':
        return const Color(0xFF2E7D32);
      case 'payment_rejected':
        return const Color(0xFFE52D27);
      default:
        return const Color(0xFF1976D2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat(
      'dd MMM, HH:mm',
      'id_ID',
    ).format(notif.createdAt);

    return InkWell(
      onTap: onTap,
      child: Container(
        color: notif.isRead ? Colors.white : const Color(0xFFFFF5F5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, color: _iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: notif.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                            color: const Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE52D27),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.body,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF666666),
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF999999),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
