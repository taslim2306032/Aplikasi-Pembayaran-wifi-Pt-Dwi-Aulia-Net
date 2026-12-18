import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../data/models/package_model.dart';
import '../data/models/bill_model.dart';
import '../data/models/complaint_model.dart';
import '../data/models/payment_method_model.dart';
import '../services/push_notification_service.dart';

class CustomerProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<BillModel> _bills = [];
  List<ComplaintModel> _complaints = [];
  List<PaymentMethodModel> _paymentMethods = [];
  PackageModel? _activePackage;
  bool _isLoading = false;

  List<BillModel> get bills => _bills;
  List<ComplaintModel> get complaints => _complaints;
  List<PaymentMethodModel> get paymentMethods => _paymentMethods;
  PackageModel? get activePackage => _activePackage;
  bool get isLoading => _isLoading;

  List<BillModel> get unpaidBills =>
      _bills.where((b) => b.status == 'unpaid').toList();
  List<BillModel> get pendingBills =>
      _bills.where((b) => b.status == 'pending').toList();
  List<BillModel> get paidBills =>
      _bills.where((b) => b.status == 'paid').toList();

  Future<void> fetchCustomerData(int userId, int? packageId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Fetch package
      if (packageId != null) {
        _activePackage = await _dbHelper.getPackage(packageId);
      } else {
        _activePackage = null;
      }

      // 2. Fetch bills
      _bills = await _dbHelper.getBillsByUserId(userId);

      // 3. Fetch complaints
      _complaints = await _dbHelper.getComplaintsByUserId(userId);

      // 4. Fetch payment methods
      _paymentMethods = await _dbHelper.getPaymentMethods();
    } catch (e) {
      debugPrint("Fetch customer data error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> payWithReceipt(
    int billId,
    String paymentMethod,
    dynamic imageBytes,
  ) async {
    _isLoading = true;
    notifyListeners();

    // 1. Upload the image to Supabase Storage
    final String? receiptUrl = await _dbHelper.uploadReceipt(
      billId,
      imageBytes,
    );

    if (receiptUrl != null) {
      // 2. Update the bill status to 'pending' with receipt URL
      final billIndex = _bills.indexWhere((b) => b.id == billId);
      if (billIndex != -1) {
        final now = DateTime.now();
        final dateStr =
            "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

        final updatedBill = _bills[billIndex].copyWith(
          status: 'pending',
          paymentDate: dateStr,
          paymentMethod: paymentMethod,
          receiptUrl: receiptUrl,
        );

        final rows = await _dbHelper.updateBill(updatedBill);
        if (rows > 0) {
          _bills[billIndex] = updatedBill;
          
          // OneSignal: Notify admin about the payment
          PushNotificationService.sendNotification(
            targetExternalId: 'admin',
            title: 'Pembayaran Baru',
            message: 'Tagihan bulan ${updatedBill.month} telah dibayar dan menunggu verifikasi.',
          );

          _isLoading = false;
          notifyListeners();
          return true;
        }
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> submitComplaint(
    int userId,
    String title,
    String description,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final dateStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      final newComplaint = ComplaintModel(
        userId: userId,
        title: title,
        description: description,
        status: 'pending',
        createdAt: dateStr,
      );

      final id = await _dbHelper.insertComplaint(newComplaint);
      if (id > 0) {
        _complaints.insert(0, newComplaint.copyWith(id: id));
        
        // OneSignal: Notify admin about the new complaint
        PushNotificationService.sendNotification(
          targetExternalId: 'admin',
          title: 'Aduan Baru',
          message: title,
        );

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Submit complaint error: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
