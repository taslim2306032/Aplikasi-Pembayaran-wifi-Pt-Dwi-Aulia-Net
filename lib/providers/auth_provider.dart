import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../data/models/user_model.dart';
import '../data/models/bill_model.dart';
import '../services/push_notification_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _dbHelper.login(username, password);
      if (user != null) {
        _currentUser = user;
        
        // OneSignal: set external user ID for targeted push notifications
        if (user.role == 'admin') {
          PushNotificationService.login('admin');
        } else if (user.id != null) {
          PushNotificationService.login(user.id.toString());
        }

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Login error: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> registerCustomer({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String address,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Generate customer number: 1224 + random 8 digits
      final String customerNumber = '1224${DateTime.now().millisecondsSinceEpoch.toString().substring(5, 13)}';
      
      // Default to "IndiHome Paket Jaringan 10 Mbps" (first package, usually id = 2, wait, pkg1Id = 1, pkg2Id = 2)
      final packages = await _dbHelper.getPackages();
      final defaultPackageId = packages.isNotEmpty ? packages.first.id : null;

      final newUser = UserModel(
        username: username,
        password: password,
        name: name,
        phone: phone,
        address: address,
        role: 'pelanggan',
        customerNumber: customerNumber,
        packageId: defaultPackageId,
      );

      final registeredUserId = await _dbHelper.register(newUser);
      
      if (registeredUserId > 0) {
        // Auto-generate first bill for the registered user
        if (defaultPackageId != null && packages.isNotEmpty) {
          final defaultPrice = packages.first.price;
          final now = DateTime.now();
          final months = [
            "Januari", "Februari", "Maret", "April", "Mei", "Juni",
            "Juli", "Agustus", "September", "Oktober", "November", "Desember"
          ];
          // Jika daftar setelah tanggal 5, jatuh tempo mulai bulan berikutnya.
          final due = now.day > 5 ? DateTime(now.year, now.month + 1, 5) : DateTime(now.year, now.month, 5);
          final billMonth = "${months[due.month - 1]} ${due.year}";
          final dueDateStr = '5 ${months[due.month - 1]} ${due.year}';
          
          await _dbHelper.insertBill(
            BillModel(
              userId: registeredUserId,
              month: billMonth,
              amount: defaultPrice,
              dueDate: dueDateStr,
              status: 'unpaid',
            ),
          );
        }
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Registration error: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    PushNotificationService.logout();
    notifyListeners();
  }

  Future<void> reloadCurrentUser() async {
    if (_currentUser != null && _currentUser!.id != null) {
      final updatedUser = await _dbHelper.getUser(_currentUser!.id!);
      if (updatedUser != null) {
        _currentUser = updatedUser;
        notifyListeners();
      }
    }
  }

  Future<bool> updateProfile(UserModel updatedUser) async {
    _isLoading = true;
    notifyListeners();

    try {
      final rows = await _dbHelper.updateUser(updatedUser);
      if (rows > 0) {
        _currentUser = updatedUser;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Update profile error: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
