import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/user_model.dart';
import 'models/package_model.dart';
import 'models/bill_model.dart';
import 'models/complaint_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Helper getter to check if Supabase has been initialized
  bool get _isSupabaseActive {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  // Web Mock Lists (In-memory database for local fallback)
  static final List<UserModel> _mockUsers = [];
  static final List<PackageModel> _mockPackages = [];
  static final List<BillModel> _mockBills = [];
  static final List<ComplaintModel> _mockComplaints = [];
  static bool _webInitialized = false;

  static void _initWebData() {
    if (_webInitialized) return;
    
    // Seed Packages
    _mockPackages.addAll([
      PackageModel(id: 1, name: 'Dwi Aulia Net Paket Jaringan 10 Mbps', speed: 10, price: 150000.0),
      PackageModel(id: 2, name: 'Dwi Aulia Net Paket Keluarga 30 Mbps', speed: 30, price: 280000.0),
      PackageModel(id: 3, name: 'Dwi Aulia Net Paket Gamer 50 Mbps', speed: 50, price: 380000.0),
      PackageModel(id: 4, name: 'Dwi Aulia Net Paket Premium 100 Mbps', speed: 100, price: 550000.0),
    ]);

    // Seed Users (Admin & 2 Customers)
    _mockUsers.addAll([
      UserModel(id: 1, username: 'admin', password: 'admin123', name: 'Super Admin Dwi Aulia Net', phone: '081122334455', address: 'Kantor Dwi Aulia Net', role: 'admin'),
      UserModel(id: 2, username: 'budi', password: 'budi123', name: 'Budi Santoso', phone: '087712345678', address: 'Jl. Melati No. 12, Bandung', role: 'pelanggan', customerNumber: '122456789012', packageId: 2),
      UserModel(id: 3, username: 'ani', password: 'ani123', name: 'Ani Wijaya', phone: '085612345678', address: 'Jl. Mawar No. 4, Surabaya', role: 'pelanggan', customerNumber: '122456789013', packageId: 3),
    ]);

    // Seed Bills
    _mockBills.addAll([
      BillModel(id: 1, userId: 2, month: 'Mei 2026', amount: 280000.0, dueDate: '25 Mei 2026', status: 'paid', paymentDate: '2026-05-09 10:15:30', paymentMethod: 'BCA Virtual Account'),
      BillModel(id: 2, userId: 2, month: 'Juni 2026', amount: 280000.0, dueDate: '25 Juni 2026', status: 'unpaid'),
      BillModel(id: 3, userId: 3, month: 'Mei 2026', amount: 380000.0, dueDate: '25 Mei 2026', status: 'paid', paymentDate: '2026-05-10 14:22:11', paymentMethod: 'GoPay E-Wallet'),
      BillModel(id: 4, userId: 3, month: 'Juni 2026', amount: 380000.0, dueDate: '25 Juni 2026', status: 'paid', paymentDate: '2026-06-08 09:11:45', paymentMethod: 'Mandiri Virtual Account'),
    ]);

    // Seed Complaints
    _mockComplaints.addAll([
      ComplaintModel(id: 1, userId: 2, title: 'Koneksi Lambat', description: 'Kecepatan internet terasa lambat semenjak hujan deras kemarin malam. Kecepatan download hanya 2 Mbps.', status: 'processing', createdAt: '2026-06-22 08:30:00'),
      ComplaintModel(id: 2, userId: 3, title: 'Kabel Fiber Optik Putus', description: 'Ada perbaikan selokan di depan rumah dan alat berat merusak kabel fiber optik yang masuk ke rumah.', status: 'resolved', createdAt: '2026-05-15 11:20:00'),
    ]);

    _webInitialized = true;
  }

  // SQLite database helper for desktop (local database when Supabase is not active)
  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('SQLite is not supported on Web. Use mock data lists instead.');
    }
    if (_database != null) return _database!;

    if (Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    _database = await _initDB('dwi_aulia_net.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textNullType = 'TEXT';
    const integerType = 'INTEGER NOT NULL';
    const integerNullType = 'INTEGER';
    const realType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE packages (
        id $idType,
        name $textType,
        speed $integerType,
        price $realType
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        username $textType UNIQUE,
        password $textType,
        name $textType,
        phone $textType,
        address $textType,
        role $textType,
        customer_number $textNullType,
        package_id $integerNullType,
        FOREIGN KEY (package_id) REFERENCES packages (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bills (
        id $idType,
        user_id $integerType,
        month $textType,
        amount $realType,
        due_date $textType,
        status $textType,
        payment_date $textNullType,
        payment_method $textNullType,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE complaints (
        id $idType,
        user_id $integerType,
        title $textType,
        description $textType,
        status $textType,
        created_at $textType,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await _seedData(db);
  }

  Future _seedData(Database db) async {
    await db.insert('packages', {'name': 'Dwi Aulia Net Paket Jaringan 10 Mbps', 'speed': 10, 'price': 150000.0});
    final pkg2Id = await db.insert('packages', {'name': 'Dwi Aulia Net Paket Keluarga 30 Mbps', 'speed': 30, 'price': 280000.0});
    final pkg3Id = await db.insert('packages', {'name': 'Dwi Aulia Net Paket Gamer 50 Mbps', 'speed': 50, 'price': 380000.0});
    await db.insert('packages', {'name': 'Dwi Aulia Net Paket Premium 100 Mbps', 'speed': 100, 'price': 550000.0});

    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'name': 'Super Admin Dwi Aulia Net',
      'phone': '081122334455',
      'address': 'Kantor Dwi Aulia Net',
      'role': 'admin',
      'customer_number': null,
      'package_id': null,
    });

    final cust1Id = await db.insert('users', {
      'username': 'budi',
      'password': 'budi123',
      'name': 'Budi Santoso',
      'phone': '087712345678',
      'address': 'Jl. Melati No. 12, Bandung',
      'role': 'pelanggan',
      'customer_number': '122456789012',
      'package_id': pkg2Id,
    });

    final cust2Id = await db.insert('users', {
      'username': 'ani',
      'password': 'ani123',
      'name': 'Ani Wijaya',
      'phone': '085612345678',
      'address': 'Jl. Mawar No. 4, Surabaya',
      'role': 'pelanggan',
      'customer_number': '122456789013',
      'package_id': pkg3Id,
    });

    await db.insert('bills', {
      'user_id': cust1Id,
      'month': 'Mei 2026',
      'amount': 280000.0,
      'due_date': '25 Mei 2026',
      'status': 'paid',
      'payment_date': '2026-05-09 10:15:30',
      'payment_method': 'BCA Virtual Account',
    });
    await db.insert('bills', {
      'user_id': cust1Id,
      'month': 'Juni 2026',
      'amount': 280000.0,
      'due_date': '25 Juni 2026',
      'status': 'unpaid',
      'payment_date': null,
      'payment_method': null,
    });

    await db.insert('bills', {
      'user_id': cust2Id,
      'month': 'Mei 2026',
      'amount': 380000.0,
      'due_date': '25 Mei 2026',
      'status': 'paid',
      'payment_date': '2026-05-10 14:22:11',
      'payment_method': 'GoPay E-Wallet',
    });
    await db.insert('bills', {
      'user_id': cust2Id,
      'month': 'Juni 2026',
      'amount': 380000.0,
      'due_date': '25 Juni 2026',
      'status': 'paid',
      'payment_date': '2026-06-08 09:11:45',
      'payment_method': 'Mandiri Virtual Account',
    });

    await db.insert('complaints', {
      'user_id': cust1Id,
      'title': 'Koneksi Lambat',
      'description': 'Kecepatan internet terasa lambat semenjak hujan deras kemarin malam. Kecepatan download hanya 2 Mbps.',
      'status': 'processing',
      'created_at': '2026-06-22 08:30:00',
    });

    await db.insert('complaints', {
      'user_id': cust2Id,
      'title': 'Kabel Fiber Optik Putus',
      'description': 'Ada perbaikan selokan di depan rumah dan alat berat merusak kabel fiber optik yang masuk ke rumah.',
      'status': 'resolved',
      'created_at': '2026-05-15 11:20:00',
    });
  }

  // --- USER OPERATIONS ---
  Future<UserModel?> login(String username, String password) async {
    if (!_isSupabaseActive) {
      _initWebData();
      try {
        return _mockUsers.firstWhere(
          (u) => u.username == username && u.password == password,
        );
      } catch (_) {
        return null;
      }
    }
    
    try {
      final response = await Supabase.instance.client
          .from('users')
          .select()
          .eq('username', username)
          .eq('password', password)
          .maybeSingle();
      if (response != null) {
        return UserModel.fromMap(response);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Supabase login error: $e');
    }
    return null;
  }

  Future<int> register(UserModel user) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final newId = _mockUsers.isEmpty ? 1 : _mockUsers.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
      final registered = user.copyWith(id: newId);
      _mockUsers.add(registered);
      return newId;
    }

    try {
      final userMap = user.toMap();
      userMap.remove('id'); // ID is auto-incremented by Supabase
      final response = await Supabase.instance.client
          .from('users')
          .insert(userMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase register error: $e');
      rethrow;
    }
  }

  Future<List<UserModel>> getUsers({String? role}) async {
    if (!_isSupabaseActive) {
      _initWebData();
      if (role != null) {
        return _mockUsers.where((u) => u.role == role).toList();
      }
      return List.from(_mockUsers);
    }

    try {
      var query = Supabase.instance.client.from('users').select();
      if (role != null) {
        query = query.eq('role', role);
      }
      final response = await query;
      return (response as List).map((map) => UserModel.fromMap(map)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getUsers error: $e');
      return [];
    }
  }

  Future<UserModel?> getUser(int id) async {
    if (!_isSupabaseActive) {
      _initWebData();
      try {
        return _mockUsers.firstWhere((u) => u.id == id);
      } catch (_) {
        return null;
      }
    }

    try {
      final response = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (response != null) {
        return UserModel.fromMap(response);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getUser error: $e');
    }
    return null;
  }

  Future<int> updateUser(UserModel user) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockUsers.indexWhere((u) => u.id == user.id);
      if (idx != -1) {
        _mockUsers[idx] = user;
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('users')
          .update(user.toMap())
          .eq('id', user.id!);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase updateUser error: $e');
      return 0;
    }
  }

  Future<int> deleteUser(int id) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockUsers.indexWhere((u) => u.id == id);
      if (idx != -1) {
        _mockUsers.removeAt(idx);
        _mockBills.removeWhere((b) => b.userId == id);
        _mockComplaints.removeWhere((c) => c.userId == id);
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('users')
          .delete()
          .eq('id', id);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase deleteUser error: $e');
      return 0;
    }
  }

  // --- PACKAGE OPERATIONS ---
  Future<List<PackageModel>> getPackages() async {
    if (!_isSupabaseActive) {
      _initWebData();
      return List.from(_mockPackages);
    }

    try {
      final response = await Supabase.instance.client.from('packages').select();
      return (response as List).map((map) => PackageModel.fromMap(map)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getPackages error: $e');
      return [];
    }
  }

  Future<PackageModel?> getPackage(int id) async {
    if (!_isSupabaseActive) {
      _initWebData();
      try {
        return _mockPackages.firstWhere((p) => p.id == id);
      } catch (_) {
        return null;
      }
    }

    try {
      final response = await Supabase.instance.client
          .from('packages')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (response != null) {
        return PackageModel.fromMap(response);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getPackage error: $e');
    }
    return null;
  }

  Future<int> insertPackage(PackageModel package) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final newId = _mockPackages.isEmpty ? 1 : _mockPackages.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
      _mockPackages.add(package.copyWith(id: newId));
      return newId;
    }

    try {
      final packageMap = package.toMap();
      packageMap.remove('id');
      final response = await Supabase.instance.client
          .from('packages')
          .insert(packageMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase insertPackage error: $e');
      rethrow;
    }
  }

  Future<int> updatePackage(PackageModel package) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockPackages.indexWhere((p) => p.id == package.id);
      if (idx != -1) {
        _mockPackages[idx] = package;
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('packages')
          .update(package.toMap())
          .eq('id', package.id!);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase updatePackage error: $e');
      return 0;
    }
  }

  Future<int> deletePackage(int id) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockPackages.indexWhere((p) => p.id == id);
      if (idx != -1) {
        _mockPackages.removeAt(idx);
        for (int i = 0; i < _mockUsers.length; i++) {
          if (_mockUsers[i].packageId == id) {
            _mockUsers[i] = _mockUsers[i].copyWith(packageId: null);
          }
        }
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('packages')
          .delete()
          .eq('id', id);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase deletePackage error: $e');
      return 0;
    }
  }

  // --- BILL OPERATIONS ---
  Future<List<BillModel>> getAllBills() async {
    if (!_isSupabaseActive) {
      _initWebData();
      final list = List<BillModel>.from(_mockBills);
      list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return list;
    }

    try {
      final response = await Supabase.instance.client
          .from('bills')
          .select()
          .order('id', ascending: false);
      return (response as List).map((map) => BillModel.fromMap(map)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getAllBills error: $e');
      return [];
    }
  }

  Future<List<BillModel>> getBillsByUserId(int userId) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final list = _mockBills.where((b) => b.userId == userId).toList();
      list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return list;
    }

    try {
      final response = await Supabase.instance.client
          .from('bills')
          .select()
          .eq('user_id', userId)
          .order('id', ascending: false);
      return (response as List).map((map) => BillModel.fromMap(map)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getBillsByUserId error: $e');
      return [];
    }
  }

  Future<int> insertBill(BillModel bill) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final newId = _mockBills.isEmpty ? 1 : _mockBills.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
      _mockBills.add(bill.copyWith(id: newId));
      return newId;
    }

    try {
      final billMap = bill.toMap();
      billMap.remove('id');
      final response = await Supabase.instance.client
          .from('bills')
          .insert(billMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase insertBill error: $e');
      rethrow;
    }
  }

  Future<int> updateBill(BillModel bill) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockBills.indexWhere((b) => b.id == bill.id);
      if (idx != -1) {
        _mockBills[idx] = bill;
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('bills')
          .update(bill.toMap())
          .eq('id', bill.id!);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase updateBill error: $e');
      return 0;
    }
  }

  Future<int> deleteBill(int id) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockBills.indexWhere((b) => b.id == id);
      if (idx != -1) {
        _mockBills.removeAt(idx);
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('bills')
          .delete()
          .eq('id', id);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase deleteBill error: $e');
      return 0;
    }
  }

  // --- COMPLAINT OPERATIONS ---
  Future<List<ComplaintModel>> getAllComplaints() async {
    if (!_isSupabaseActive) {
      _initWebData();
      final list = List<ComplaintModel>.from(_mockComplaints);
      list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return list;
    }

    try {
      final response = await Supabase.instance.client
          .from('complaints')
          .select()
          .order('id', ascending: false);
      return (response as List).map((map) => ComplaintModel.fromMap(map)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getAllComplaints error: $e');
      return [];
    }
  }

  Future<List<ComplaintModel>> getComplaintsByUserId(int userId) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final list = _mockComplaints.where((c) => c.userId == userId).toList();
      list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return list;
    }

    try {
      final response = await Supabase.instance.client
          .from('complaints')
          .select()
          .eq('user_id', userId)
          .order('id', ascending: false);
      return (response as List).map((map) => ComplaintModel.fromMap(map)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Supabase getComplaintsByUserId error: $e');
      return [];
    }
  }

  Future<int> insertComplaint(ComplaintModel complaint) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final newId = _mockComplaints.isEmpty ? 1 : _mockComplaints.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
      _mockComplaints.add(complaint.copyWith(id: newId));
      return newId;
    }

    try {
      final complaintMap = complaint.toMap();
      complaintMap.remove('id');
      final response = await Supabase.instance.client
          .from('complaints')
          .insert(complaintMap)
          .select('id')
          .single();
      return response['id'] as int;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase insertComplaint error: $e');
      rethrow;
    }
  }

  Future<int> updateComplaint(ComplaintModel complaint) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockComplaints.indexWhere((c) => c.id == complaint.id);
      if (idx != -1) {
        _mockComplaints[idx] = complaint;
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('complaints')
          .update(complaint.toMap())
          .eq('id', complaint.id!);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase updateComplaint error: $e');
      return 0;
    }
  }

  Future<int> deleteComplaint(int id) async {
    if (!_isSupabaseActive) {
      _initWebData();
      final idx = _mockComplaints.indexWhere((c) => c.id == id);
      if (idx != -1) {
        _mockComplaints.removeAt(idx);
        return 1;
      }
      return 0;
    }

    try {
      await Supabase.instance.client
          .from('complaints')
          .delete()
          .eq('id', id);
      return 1;
    } catch (e) {
      // ignore: avoid_print
      print('Supabase deleteComplaint error: $e');
      return 0;
    }
  }
}
