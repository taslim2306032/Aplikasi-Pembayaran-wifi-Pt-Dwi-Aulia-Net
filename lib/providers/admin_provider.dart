import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../data/models/user_model.dart';
import '../data/models/package_model.dart';
import '../data/models/bill_model.dart';
import '../data/models/complaint_model.dart';
import '../data/models/payment_method_model.dart';
import '../services/push_notification_service.dart';

class AdminProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<UserModel> _customers = [];
  List<PackageModel> _packages = [];
  List<BillModel> _bills = [];
  List<ComplaintModel> _complaints = [];
  List<PaymentMethodModel> _paymentMethods = [];
  bool _isLoading = false;

  List<UserModel> get customers => _customers;
  List<PackageModel> get packages => _packages;
  List<BillModel> get bills => _bills;
  List<ComplaintModel> get complaints => _complaints;
  List<PaymentMethodModel> get paymentMethods => _paymentMethods;
  bool get isLoading => _isLoading;

  // --- Dashboard Getters ---
  double get totalRevenue {
    return _bills
        .where((bill) => bill.status == 'paid')
        .fold(0.0, (sum, bill) => sum + bill.amount);
  }

  int get totalActiveCustomers => _customers.length;

  int get totalPendingBills {
    return _bills.where((bill) => bill.status == 'unpaid').length;
  }

  int get totalPendingVerification {
    return _bills.where((bill) => bill.status == 'pending').length;
  }

  int get totalPendingComplaints {
    return _complaints.where((c) => c.status != 'resolved').length;
  }

  // --- Fetching Data ---
  Future<void> fetchAllData() async {
    _isLoading = true;
    notifyListeners();

    await fetchCustomers();
    await fetchPackages();
    await fetchBills();
    await fetchComplaints();
    await fetchPaymentMethods();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCustomers() async {
    try {
      _customers = await _dbHelper.getUsers(role: 'pelanggan');
    } catch (e) {
      debugPrint("Fetch customers error: $e");
    }
  }

  Future<void> fetchPackages() async {
    try {
      _packages = await _dbHelper.getPackages();
    } catch (e) {
      debugPrint("Fetch packages error: $e");
    }
  }

  Future<void> fetchBills() async {
    try {
      _bills = await _dbHelper.getAllBills();
    } catch (e) {
      debugPrint("Fetch bills error: $e");
    }
  }

  Future<void> fetchComplaints() async {
    try {
      _complaints = await _dbHelper.getAllComplaints();
    } catch (e) {
      debugPrint("Fetch complaints error: $e");
    }
  }

  Future<void> fetchPaymentMethods() async {
    try {
      _paymentMethods = await _dbHelper.getPaymentMethods();
    } catch (e) {
      debugPrint("Fetch payment methods error: $e");
    }
  }

  // --- Customer CRUD ---
  Future<bool> addCustomer({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String address,
    required int? packageId,
  }) async {
    try {
      final customerNumber =
          '1224${DateTime.now().millisecondsSinceEpoch.toString().substring(5, 13)}';
      final newUser = UserModel(
        username: username,
        password: password,
        name: name,
        phone: phone,
        address: address,
        role: 'pelanggan',
        customerNumber: customerNumber,
        packageId: packageId,
      );

      final id = await _dbHelper.register(newUser);
      if (id > 0) {
        await fetchCustomers();

        // Auto-generate bill if package is selected
        if (packageId != null) {
          try {
            final pkgList = _packages.where((p) => p.id == packageId).toList();
            if (pkgList.isNotEmpty) {
              final pkg = pkgList.first;
              final now = DateTime.now();
              final months = [
                "Januari",
                "Februari",
                "Maret",
                "April",
                "Mei",
                "Juni",
                "Juli",
                "Agustus",
                "September",
                "Oktober",
                "November",
                "Desember",
              ];
              final currentMonthStr = "${months[now.month - 1]} ${now.year}";

              await _dbHelper.insertBill(
                BillModel(
                  userId: id,
                  month: currentMonthStr,
                  amount: pkg.price,
                  dueDate: '25 ${months[now.month - 1]} ${now.year}',
                  status: 'unpaid',
                ),
              );
              await fetchBills();
            }
          } catch (billError) {
            debugPrint("Auto-bill generation error: $billError");
            // We don't return false because the customer was successfully registered
          }
        }

        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Add customer error: $e");
    }
    return false;
  }

  Future<bool> editCustomer(UserModel user) async {
    try {
      final rows = await _dbHelper.updateUser(user);
      if (rows > 0) {
        await fetchCustomers();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Edit customer error: $e");
    }
    return false;
  }

  Future<bool> deleteCustomer(int userId) async {
    try {
      final rows = await _dbHelper.deleteUser(userId);
      if (rows > 0) {
        await fetchCustomers();
        await fetchBills(); // Cascadeless or cascaded deletion
        await fetchComplaints();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete customer error: $e");
    }
    return false;
  }

  // --- Package CRUD ---
  Future<bool> addPackage(String name, int speed, double price) async {
    try {
      final newPkg = PackageModel(name: name, speed: speed, price: price);
      final id = await _dbHelper.insertPackage(newPkg);
      if (id > 0) {
        await fetchPackages();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Add package error: $e");
    }
    return false;
  }

  Future<bool> editPackage(PackageModel package) async {
    try {
      final rows = await _dbHelper.updatePackage(package);
      if (rows > 0) {
        await fetchPackages();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Edit package error: $e");
    }
    return false;
  }

  Future<bool> deletePackage(int packageId) async {
    try {
      final rows = await _dbHelper.deletePackage(packageId);
      if (rows > 0) {
        await fetchPackages();
        await fetchCustomers(); // Packages references updated to null
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete package error: $e");
    }
    return false;
  }

  // --- Bill Management ---
  Future<bool> generateBillForUser(
    int userId,
    String month,
    double amount,
    String dueDate,
  ) async {
    final newBill = BillModel(
      userId: userId,
      month: month,
      amount: amount,
      dueDate: dueDate,
      status: 'unpaid',
    );
    final id = await _dbHelper.insertBill(newBill);
    if (id > 0) {
      await fetchBills();
      
      // OneSignal: Notify customer about new bill
      PushNotificationService.sendNotification(
        targetExternalId: userId.toString(),
        title: 'Tagihan Baru',
        message: 'Tagihan bulan $month telah diterbitkan.',
      );

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<int> generateMassBills(
    List<int> userIds,
    String month,
    String dueDate,
  ) async {
    _isLoading = true;
    notifyListeners();

    int successCount = 0;
    try {
      for (int userId in userIds) {
        final user = _customers.firstWhere((u) => u.id == userId);
        if (user.packageId != null) {
          final pkg = _packages.firstWhere(
            (p) => p.id == user.packageId,
            orElse: () => PackageModel(name: '', speed: 0, price: 0),
          );

          if (pkg.price > 0) {
            final newBill = BillModel(
              userId: userId,
              month: month,
              amount: pkg.price,
              dueDate: dueDate,
              status: 'unpaid',
            );
            final id = await _dbHelper.insertBill(newBill);
            if (id > 0) {
              successCount++;
              
              // OneSignal: Notify customer about new bill
              PushNotificationService.sendNotification(
                targetExternalId: userId.toString(),
                title: 'Tagihan Baru',
                message: 'Tagihan bulan $month telah diterbitkan.',
              );
            }
          }
        }
      }
      await fetchBills();
    } catch (e) {
      debugPrint("Mass bill generation error: $e");
    }

    _isLoading = false;
    notifyListeners();
    return successCount;
  }

  Future<bool> verifyPayment(
    int billId,
    bool isApproved, {
    String? adminNote,
  }) async {
    try {
      final rows = await _dbHelper.verifyBill(
        billId,
        isApproved,
        adminNote: adminNote,
      );
      if (rows > 0) {
        await fetchBills();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Verify payment error: $e");
    }
    return false;
  }

  Future<bool> deleteBill(int billId) async {
    try {
      final rows = await _dbHelper.deleteBill(billId);
      if (rows > 0) {
        await fetchBills();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete bill error: $e");
    }
    return false;
  }

  Future<bool> deleteAllBills() async {
    try {
      final rows = await _dbHelper.deleteAllBills();
      if (rows > 0) {
        await fetchBills();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete all bills error: $e");
    }
    return false;
  }

  // --- Complaint Management ---
  Future<bool> updateComplaintStatus(int complaintId, String status) async {
    try {
      final compList = _complaints.where((c) => c.id == complaintId).toList();
      if (compList.isNotEmpty) {
        final updatedComp = compList.first.copyWith(status: status);
        final rows = await _dbHelper.updateComplaint(updatedComp);
        if (rows > 0) {
          await fetchComplaints();
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      debugPrint("Update complaint error: $e");
    }
    return false;
  }

  Future<bool> deleteComplaint(int complaintId) async {
    try {
      final rows = await _dbHelper.deleteComplaint(complaintId);
      if (rows > 0) {
        await fetchComplaints();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete complaint error: $e");
    }
    return false;
  }

  Future<int> deleteMultipleComplaints(List<int> complaintIds) async {
    _isLoading = true;
    notifyListeners();

    int successCount = 0;
    try {
      for (int id in complaintIds) {
        final rows = await _dbHelper.deleteComplaint(id);
        if (rows > 0) successCount++;
      }
      if (successCount > 0) {
        await fetchComplaints();
      }
    } catch (e) {
      debugPrint("Delete multiple complaints error: $e");
    }

    _isLoading = false;
    notifyListeners();
    return successCount;
  }

  // --- Payment Method Management ---
  Future<bool> addPaymentMethod({
    required String name,
    required String category,
    required String accountNumber,
    required String accountName,
  }) async {
    try {
      final newMethod = PaymentMethodModel(
        name: name,
        category: category,
        accountNumber: accountNumber,
        accountName: accountName,
      );
      final id = await _dbHelper.insertPaymentMethod(newMethod);
      if (id > 0) {
        await fetchPaymentMethods();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Add payment method error: $e");
    }
    return false;
  }

  Future<bool> editPaymentMethod(PaymentMethodModel method) async {
    try {
      final rows = await _dbHelper.updatePaymentMethod(method);
      if (rows > 0) {
        await fetchPaymentMethods();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Edit payment method error: $e");
    }
    return false;
  }

  Future<bool> deletePaymentMethod(int methodId) async {
    try {
      final rows = await _dbHelper.deletePaymentMethod(methodId);
      if (rows > 0) {
        await fetchPaymentMethods();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete payment method error: $e");
    }
    return false;
  }
}
