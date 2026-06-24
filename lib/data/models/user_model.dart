class UserModel {
  final int? id;
  final String username;
  final String password;
  final String name;
  final String phone;
  final String address;
  final String role; // 'admin' or 'pelanggan'
  final String? customerNumber;
  final int? packageId;

  UserModel({
    this.id,
    required this.username,
    required this.password,
    required this.name,
    required this.phone,
    required this.address,
    required this.role,
    this.customerNumber,
    this.packageId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'name': name,
      'phone': phone,
      'address': address,
      'role': role,
      'customer_number': customerNumber,
      'package_id': packageId,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      name: map['name'],
      phone: map['phone'],
      address: map['address'],
      role: map['role'],
      customerNumber: map['customer_number'],
      packageId: map['package_id'],
    );
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? password,
    String? name,
    String? phone,
    String? address,
    String? role,
    String? customerNumber,
    int? packageId,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
      customerNumber: customerNumber ?? this.customerNumber,
      packageId: packageId ?? this.packageId,
    );
  }
}
