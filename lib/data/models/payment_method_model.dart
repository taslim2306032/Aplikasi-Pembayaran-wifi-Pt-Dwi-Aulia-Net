class PaymentMethodModel {
  final int? id;
  final String name;
  final String category; // 'Bank Transfer' or 'E-Wallet'
  final String accountNumber;
  final String accountName;

  PaymentMethodModel({
    this.id,
    required this.name,
    required this.category,
    required this.accountNumber,
    required this.accountName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'account_number': accountNumber,
      'account_name': accountName,
    };
  }

  factory PaymentMethodModel.fromMap(Map<String, dynamic> map) {
    return PaymentMethodModel(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      accountNumber: map['account_number'],
      accountName: map['account_name'],
    );
  }

  PaymentMethodModel copyWith({
    int? id,
    String? name,
    String? category,
    String? accountNumber,
    String? accountName,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      accountNumber: accountNumber ?? this.accountNumber,
      accountName: accountName ?? this.accountName,
    );
  }
}
