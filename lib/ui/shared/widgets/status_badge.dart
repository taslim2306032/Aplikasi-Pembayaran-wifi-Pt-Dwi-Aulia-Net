import 'package:flutter/material.dart';
import '../theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'paid':
        backgroundColor = AppTheme.success.withValues(alpha: 0.1);
        textColor = AppTheme.success;
        label = 'Berhasil';
        icon = Icons.check_circle_outline;
        break;
      case 'unpaid':
        backgroundColor = AppTheme.primary.withValues(alpha: 0.1);
        textColor = AppTheme.primary;
        label = 'Gagal / Belum Bayar';
        icon = Icons.error_outline;
        break;
      case 'pending':
        backgroundColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange[800]!;
        label = 'Pending';
        icon = Icons.hourglass_empty;
        break;
      case 'processing':
        backgroundColor = AppTheme.accent.withValues(alpha: 0.1);
        textColor = AppTheme.accent;
        label = 'Diproses';
        icon = Icons.engineering_outlined;
        break;
      case 'resolved':
        backgroundColor = AppTheme.success.withValues(alpha: 0.1);
        textColor = AppTheme.success;
        label = 'Selesai';
        icon = Icons.done_all;
        break;
      default:
        backgroundColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey;
        label = status;
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
