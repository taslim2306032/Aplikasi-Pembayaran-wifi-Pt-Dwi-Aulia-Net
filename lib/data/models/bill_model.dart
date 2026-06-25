class BillModel {
  final int? id;
  final int userId;
  final String month;
  final double amount;
  final String dueDate;
  final String status; // 'unpaid', 'pending', or 'paid'
  final String? paymentDate;
  final String? paymentMethod;
  final String? receiptUrl; // URL for the payment proof image
  final String? adminNotes; // Notes from admin (e.g., rejection reason)

  BillModel({
    this.id,
    required this.userId,
    required this.month,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paymentDate,
    this.paymentMethod,
    this.receiptUrl,
    this.adminNotes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'month': month,
      'amount': amount,
      'due_date': dueDate,
      'status': status,
      'payment_date': paymentDate,
      'payment_method': paymentMethod,
      'receipt_url': receiptUrl,
      'admin_notes': adminNotes,
    };
  }

  factory BillModel.fromMap(Map<String, dynamic> map) {
    return BillModel(
      id: map['id'],
      userId: map['user_id'],
      month: map['month'],
      amount: map['amount'] is int
          ? (map['amount'] as int).toDouble()
          : map['amount'],
      dueDate: map['due_date'],
      status: map['status'],
      paymentDate: map['payment_date'],
      paymentMethod: map['payment_method'],
      receiptUrl: map['receipt_url'],
      adminNotes: map['admin_notes'],
    );
  }

  BillModel copyWith({
    int? id,
    int? userId,
    String? month,
    double? amount,
    String? dueDate,
    String? status,
    String? paymentDate,
    String? paymentMethod,
    String? receiptUrl,
    String? adminNotes,
  }) {
    return BillModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      month: month ?? this.month,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      adminNotes: adminNotes ?? this.adminNotes,
    );
  }
}
