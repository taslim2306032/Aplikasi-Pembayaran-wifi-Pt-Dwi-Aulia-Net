import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/user_model.dart';
import 'models/package_model.dart';
import 'models/bill_model.dart';
import 'models/complaint_model.dart';
import 'models/payment_method_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  SupabaseClient get _client => Supabase.instance.client;

  String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // --- USER OPERATIONS ---
  Future<UserModel?> login(String username, String password) async {
    try {
      final hashedPassword = hashPassword(password);
      final response = await _client
          .from('users')
          .select()
          .eq('username', username)
          .eq('password', hashedPassword)
          .maybeSingle();
      if (response != null) {
        return UserModel.fromMap(response);
      }
    } catch (e) {
      print('Supabase login error: $e');
    }
    return null;
  }

  Future<int> register(UserModel user) async {
    try {
      final userMap = user.toMap();
      userMap.remove('id');
      if (userMap['password'] != null) {
        userMap['password'] = hashPassword(userMap['password'] as String);
      }
      final response = await _client
          .from('users')
          .insert(userMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      print('Supabase register error: $e');
      rethrow;
    }
  }

  Future<List<UserModel>> getUsers({String? role}) async {
    try {
      var query = _client.from('users').select();
      if (role != null) {
        query = query.eq('role', role);
      }
      final response = await query;
      return (response as List).map((map) => UserModel.fromMap(map)).toList();
    } catch (e) {
      print('Supabase getUsers error: $e');
      return [];
    }
  }

  Future<UserModel?> getUser(int id) async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (response != null) {
        return UserModel.fromMap(response);
      }
    } catch (e) {
      print('Supabase getUser error: $e');
    }
    return null;
  }

  Future<int> updateUser(UserModel user) async {
    try {
      final data = user.toMap();
      data.remove('id'); // Remove id to avoid primary key update error
      await _client.from('users').update(data).eq('id', user.id!);
      return 1;
    } catch (e) {
      print('Supabase updateUser error: $e');
      return 0;
    }
  }

  Future<int> deleteUser(int id) async {
    try {
      // Manual cascade delete to avoid foreign key constraint errors
      await _client.from('bills').delete().eq('user_id', id);
      await _client.from('complaints').delete().eq('user_id', id);

      await _client.from('users').delete().eq('id', id);
      return 1;
    } catch (e) {
      print('Supabase deleteUser error: $e');
      return 0;
    }
  }

  // --- PACKAGE OPERATIONS ---
  Future<List<PackageModel>> getPackages() async {
    try {
      final response = await _client.from('packages').select();
      return (response as List)
          .map((map) => PackageModel.fromMap(map))
          .toList();
    } catch (e) {
      print('Supabase getPackages error: $e');
      return [];
    }
  }

  Future<PackageModel?> getPackage(int id) async {
    try {
      final response = await _client
          .from('packages')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (response != null) {
        return PackageModel.fromMap(response);
      }
    } catch (e) {
      print('Supabase getPackage error: $e');
    }
    return null;
  }

  Future<int> insertPackage(PackageModel package) async {
    try {
      final packageMap = package.toMap();
      packageMap.remove('id');
      final response = await _client
          .from('packages')
          .insert(packageMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      print('Supabase insertPackage error: $e');
      rethrow;
    }
  }

  Future<int> updatePackage(PackageModel package) async {
    try {
      await _client
          .from('packages')
          .update(package.toMap())
          .eq('id', package.id!);
      return 1;
    } catch (e) {
      print('Supabase updatePackage error: $e');
      return 0;
    }
  }

  Future<int> deletePackage(int id) async {
    try {
      await _client.from('packages').delete().eq('id', id);
      return 1;
    } catch (e) {
      print('Supabase deletePackage error: $e');
      return 0;
    }
  }

  // --- BILL OPERATIONS ---
  Future<List<BillModel>> getAllBills() async {
    try {
      final response = await _client
          .from('bills')
          .select()
          .order('id', ascending: false);
      return (response as List).map((map) => BillModel.fromMap(map)).toList();
    } catch (e) {
      print('Supabase getAllBills error: $e');
      return [];
    }
  }

  Future<List<BillModel>> getBillsByUserId(int userId) async {
    try {
      final response = await _client
          .from('bills')
          .select()
          .eq('user_id', userId)
          .order('id', ascending: false);
      return (response as List).map((map) => BillModel.fromMap(map)).toList();
    } catch (e) {
      print('Supabase getBillsByUserId error: $e');
      return [];
    }
  }

  Future<int> insertBill(BillModel bill) async {
    try {
      final billMap = bill.toMap();
      billMap.remove('id');
      final response = await _client
          .from('bills')
          .insert(billMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      print('Supabase insertBill error: $e');
      rethrow;
    }
  }

  Future<int> updateBill(BillModel bill) async {
    try {
      await _client.from('bills').update(bill.toMap()).eq('id', bill.id!);
      return 1;
    } catch (e) {
      print('Supabase updateBill error: $e');
      return 0;
    }
  }

  Future<String?> uploadReceipt(int billId, dynamic imageBytes) async {
    try {
      final fileName =
          'receipt_${billId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'receipts/$fileName';

      // Upload to storage bucket
      await _client.storage
          .from('payment_receipts')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      // Get Public URL
      final url = _client.storage.from('payment_receipts').getPublicUrl(path);

      return url;
    } catch (e) {
      print('Supabase uploadReceipt error: $e');
      return null;
    }
  }

  Future<int> verifyBill(
    int billId,
    bool isApproved, {
    String? adminNote,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'status': isApproved ? 'paid' : 'unpaid',
        'admin_notes': adminNote,
      };

      if (!isApproved) {
        updates['receipt_url'] = null; // Clear receipt if rejected
      } else {
        updates['admin_notes'] = null; // Clear notes if approved
      }

      await _client.from('bills').update(updates).eq('id', billId);
      return 1;
    } catch (e) {
      print('Supabase verifyBill error: $e');
      return 0;
    }
  }

  Future<int> deleteBill(int id) async {
    try {
      await _client.from('bills').delete().eq('id', id);
      return 1;
    } catch (e) {
      print('Supabase deleteBill error: $e');
      return 0;
    }
  }

  Future<int> deleteAllBills() async {
    try {
      // Deleting with multiple filters to act as a "clear all" or matching all IDs > 0
      await _client.from('bills').delete().neq('id', -1);
      return 1;
    } catch (e) {
      print('Supabase deleteAllBills error: $e');
      return 0;
    }
  }

  // --- COMPLAINT OPERATIONS ---
  Future<List<ComplaintModel>> getAllComplaints() async {
    try {
      final response = await _client
          .from('complaints')
          .select()
          .order('id', ascending: false);
      return (response as List)
          .map((map) => ComplaintModel.fromMap(map))
          .toList();
    } catch (e) {
      print('Supabase getAllComplaints error: $e');
      return [];
    }
  }

  Future<List<ComplaintModel>> getComplaintsByUserId(int userId) async {
    try {
      final response = await _client
          .from('complaints')
          .select()
          .eq('user_id', userId)
          .order('id', ascending: false);
      return (response as List)
          .map((map) => ComplaintModel.fromMap(map))
          .toList();
    } catch (e) {
      print('Supabase getComplaintsByUserId error: $e');
      return [];
    }
  }

  Future<int> insertComplaint(ComplaintModel complaint) async {
    try {
      final complaintMap = complaint.toMap();
      complaintMap.remove('id');
      final response = await _client
          .from('complaints')
          .insert(complaintMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      print('Supabase insertComplaint error: $e');
      rethrow;
    }
  }

  Future<int> updateComplaint(ComplaintModel complaint) async {
    try {
      await _client
          .from('complaints')
          .update(complaint.toMap())
          .eq('id', complaint.id!);
      return 1;
    } catch (e) {
      print('Supabase updateComplaint error: $e');
      return 0;
    }
  }

  Future<int> deleteComplaint(int id) async {
    try {
      await _client.from('complaints').delete().eq('id', id);
      return 1;
    } catch (e) {
      print('Supabase deleteComplaint error: $e');
      return 0;
    }
  }

  // --- PAYMENT METHOD OPERATIONS ---
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    try {
      final response = await _client.from('payment_methods').select();
      return (response as List)
          .map((map) => PaymentMethodModel.fromMap(map))
          .toList();
    } catch (e) {
      print('Supabase getPaymentMethods error: $e');
      return [];
    }
  }

  Future<int> insertPaymentMethod(PaymentMethodModel method) async {
    try {
      final methodMap = method.toMap();
      methodMap.remove('id');
      final response = await _client
          .from('payment_methods')
          .insert(methodMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      print('Supabase insertPaymentMethod error: $e');
      rethrow;
    }
  }

  Future<int> updatePaymentMethod(PaymentMethodModel method) async {
    try {
      await _client
          .from('payment_methods')
          .update(method.toMap())
          .eq('id', method.id!);
      return 1;
    } catch (e) {
      print('Supabase updatePaymentMethod error: $e');
      return 0;
    }
  }

  Future<int> deletePaymentMethod(int id) async {
    try {
      await _client.from('payment_methods').delete().eq('id', id);
      return 1;
    } catch (e) {
      print('Supabase deletePaymentMethod error: $e');
      return 0;
    }
  }

  // --- APP SETTINGS OPERATIONS ---
  Future<Map<String, dynamic>?> getAppSettings() async {
    try {
      final response = await _client
          .from('app_settings')
          .select()
          .maybeSingle();
      return response;
    } catch (e) {
      print('Supabase getAppSettings error: $e');
      return null;
    }
  }
}

