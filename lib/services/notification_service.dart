import 'dart:async';
import 'package:flutter/foundation.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Model untuk satu item notifikasi in-app
class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  bool isRead;
  final String
  type; // 'due_soon', 'overdue', 'payment_verified', 'payment_rejected'

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    required this.type,
  });
}

/// Service untuk Web Push Notification (Browser Notification API)
/// dan manajemen notifikasi in-app
class NotificationService {
  static final NotificationService instance = NotificationService._init();
  NotificationService._init();

  // Daftar notifikasi in-app
  final List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Callback untuk memberitahu listener (Provider)
  VoidCallback? onNotificationsChanged;

  // ─── Browser Web Notification API ──────────────────────────────────────────

  /// Meminta izin browser untuk menampilkan notifikasi
  Future<bool> requestPermission() async {
    if (!kIsWeb) return false;
    try {
      final globalThis = globalContext;
      final notifClass = globalThis['Notification'] as JSObject?;
      if (notifClass == null) return false;

      final permission = notifClass['permission'] as JSString?;
      if (permission?.toDart == 'granted') return true;

      // Panggil Notification.requestPermission()
      final requestFn = notifClass['requestPermission'];
      if (requestFn == null) return false;

      final result = (requestFn as JSFunction).callAsFunction(notifClass);
      if (result is JSPromise) {
        final jsResult = await result.toDart;
        final permStr = (jsResult as JSString).toDart;
        return permStr == 'granted';
      }
      return false;
    } catch (e) {
      debugPrint('NotificationService requestPermission error: $e');
      return false;
    }
  }

  /// Menampilkan browser push notification
  Future<void> showBrowserNotification({
    required String title,
    required String body,
    String icon = 'icons/Icon-192.png',
  }) async {
    if (!kIsWeb) return;
    try {
      final globalThis = globalContext;
      final notifClass = globalThis['Notification'] as JSObject?;
      if (notifClass == null) return;

      final permission = notifClass['permission'] as JSString?;
      if (permission?.toDart != 'granted') return;

      // new Notification(title, { body, icon })
      final options = JSObject();
      options['body'] = body.toJS;
      options['icon'] = icon.toJS;
      options['badge'] = icon.toJS;

      (notifClass as JSFunction).callAsConstructor(title.toJS, options);
    } catch (e) {
      debugPrint('NotificationService showBrowserNotification error: $e');
    }
  }

  // ─── In-App Notification Management ──────────────────────────────────────

  /// Tambah notifikasi baru ke daftar in-app
  void _addInAppNotification(AppNotification notif) {
    // Hindari duplikat berdasarkan ID
    if (_notifications.any((n) => n.id == notif.id)) return;
    _notifications.insert(0, notif);
    onNotificationsChanged?.call();
  }

  /// Tandai semua notifikasi sebagai sudah dibaca
  void markAllAsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    onNotificationsChanged?.call();
  }

  /// Tandai satu notifikasi sebagai sudah dibaca
  void markAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      onNotificationsChanged?.call();
    }
  }

  /// Hapus semua notifikasi
  void clearAll() {
    _notifications.clear();
    onNotificationsChanged?.call();
  }

  // ─── Bill Due Date Checker ─────────────────────────────────────────────────

  /// Cek tagihan pelanggan dan kirim notifikasi jika mendekati/melewati jatuh tempo
  /// [bills] = daftar tagihan dari provider
  /// [userName] = nama pelanggan
  Future<void> checkAndNotifyDueDates({
    required List<Map<String, dynamic>> bills,
    required String userName,
  }) async {
    final now = DateTime.now();

    for (final bill in bills) {
      final status = bill['status'] as String? ?? '';
      if (status != 'unpaid') continue; // Hanya tagihan yang belum dibayar

      final dueDateStr = bill['dueDate'] as String? ?? '';
      final month = bill['month'] as String? ?? '';
      final amount = bill['amount'] as double? ?? 0.0;
      final billId = bill['id']?.toString() ?? '';

      DateTime? dueDate;
      try {
        dueDate = DateTime.parse(dueDateStr);
      } catch (_) {
        // Coba parse format lain (dd-MM-yyyy)
        try {
          final parts = dueDateStr.split('-');
          if (parts.length == 3) {
            dueDate = DateTime(
              int.parse(parts[2]),
              int.parse(parts[1]),
              int.parse(parts[0]),
            );
          }
        } catch (_) {
          continue;
        }
      }

      if (dueDate == null) continue;

      final diff = dueDate.difference(now).inDays;
      final amountStr = _formatRupiah(amount);

      if (diff < 0) {
        // Sudah lewat jatuh tempo (overdue)
        final notifId = 'overdue_$billId';
        final notif = AppNotification(
          id: notifId,
          title: '⚠️ Tagihan Jatuh Tempo Terlewat!',
          body:
              'Tagihan $month sebesar $amountStr telah melewati jatuh tempo ${diff.abs()} hari lalu. Segera bayar!',
          createdAt: now,
          type: 'overdue',
        );
        _addInAppNotification(notif);
        await showBrowserNotification(
          title: '⚠️ Tagihan Overdue – Dwi Aulia Net',
          body: notif.body,
        );
      } else if (diff == 0) {
        // Jatuh tempo hari ini
        final notifId = 'duetoday_$billId';
        final notif = AppNotification(
          id: notifId,
          title: '🔔 Tagihan Jatuh Tempo Hari Ini!',
          body:
              'Tagihan $month sebesar $amountStr jatuh tempo HARI INI. Segera lakukan pembayaran.',
          createdAt: now,
          type: 'due_soon',
        );
        _addInAppNotification(notif);
        await showBrowserNotification(
          title: '🔔 Jatuh Tempo Hari Ini – Dwi Aulia Net',
          body: notif.body,
        );
      } else if (diff <= 3) {
        // 1-3 hari menjelang jatuh tempo
        final notifId = 'due3days_$billId';
        final notif = AppNotification(
          id: notifId,
          title: '📅 Tagihan Segera Jatuh Tempo',
          body:
              'Tagihan $month sebesar $amountStr akan jatuh tempo dalam $diff hari. Jangan sampai terlambat!',
          createdAt: now,
          type: 'due_soon',
        );
        _addInAppNotification(notif);
        await showBrowserNotification(
          title: '📅 Pengingat Tagihan – Dwi Aulia Net',
          body: notif.body,
        );
      } else if (diff <= 7) {
        // 4-7 hari menjelang jatuh tempo
        final notifId = 'due7days_$billId';
        final notif = AppNotification(
          id: notifId,
          title: '📋 Tagihan Belum Dibayar',
          body:
              'Tagihan $month sebesar $amountStr jatuh tempo dalam $diff hari ($dueDateStr).',
          createdAt: now,
          type: 'due_soon',
        );
        _addInAppNotification(notif);
      }
    }
  }

  /// Tambah notifikasi pembayaran diverifikasi
  void notifyPaymentVerified(String month, double amount) {
    final notif = AppNotification(
      id: 'verified_${DateTime.now().millisecondsSinceEpoch}',
      title: '✅ Pembayaran Dikonfirmasi',
      body:
          'Pembayaran tagihan $month sebesar ${_formatRupiah(amount)} telah dikonfirmasi oleh Admin.',
      createdAt: DateTime.now(),
      type: 'payment_verified',
    );
    _addInAppNotification(notif);
  }

  /// Tambah notifikasi pembayaran ditolak
  void notifyPaymentRejected(String month, String? reason) {
    final notif = AppNotification(
      id: 'rejected_${DateTime.now().millisecondsSinceEpoch}',
      title: '❌ Pembayaran Ditolak',
      body:
          'Bukti pembayaran tagihan $month ditolak Admin.${reason != null ? ' Alasan: $reason' : ''}',
      createdAt: DateTime.now(),
      type: 'payment_rejected',
    );
    _addInAppNotification(notif);
  }

  /// Format rupiah sederhana
  String _formatRupiah(double amount) {
    final str = amount.toStringAsFixed(0);
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
      count++;
    }
    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }
}
