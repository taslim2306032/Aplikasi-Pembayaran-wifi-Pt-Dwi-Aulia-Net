import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../data/models/bill_model.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _service = NotificationService.instance;

  bool _permissionGranted = false;
  bool get permissionGranted => _permissionGranted;

  List<AppNotification> get notifications => _service.notifications;
  int get unreadCount => _service.unreadCount;

  NotificationProvider() {
    // Daftarkan callback agar notifyListeners dipanggil ketika ada notifikasi baru
    _service.onNotificationsChanged = () {
      notifyListeners();
    };
  }

  /// Inisialisasi: minta izin notifikasi browser saat pertama kali
  Future<void> initialize() async {
    _permissionGranted = await _service.requestPermission();
    notifyListeners();
  }

  /// Periksa tagihan yang mendekati/melewati jatuh tempo dan kirim notifikasi
  Future<void> checkBillNotifications(
    List<BillModel> bills,
    String userName,
  ) async {
    final billMaps = bills
        .map(
          (b) => {
            'id': b.id,
            'status': b.status,
            'dueDate': b.dueDate,
            'month': b.month,
            'amount': b.amount,
          },
        )
        .toList();

    await _service.checkAndNotifyDueDates(bills: billMaps, userName: userName);
    notifyListeners();
  }

  /// Tandai semua notifikasi sudah dibaca
  void markAllAsRead() {
    _service.markAllAsRead();
    notifyListeners();
  }

  /// Tandai satu notifikasi sudah dibaca
  void markAsRead(String id) {
    _service.markAsRead(id);
    notifyListeners();
  }

  /// Hapus semua notifikasi
  void clearAll() {
    _service.clearAll();
    notifyListeners();
  }

  /// Notifikasi pembayaran dikonfirmasi
  void notifyPaymentVerified(String month, double amount) {
    _service.notifyPaymentVerified(month, amount);
    notifyListeners();
  }

  /// Notifikasi pembayaran ditolak
  void notifyPaymentRejected(String month, String? reason) {
    _service.notifyPaymentRejected(month, reason);
    notifyListeners();
  }

  @override
  void dispose() {
    _service.onNotificationsChanged = null;
    super.dispose();
  }
}
