class ComplaintModel {
  final int? id;
  final int userId;
  final String title;
  final String description;
  final String status; // 'pending', 'processing', 'resolved'
  final String createdAt;

  ComplaintModel({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    return ComplaintModel(
      id: map['id'],
      userId: map['user_id'],
      title: map['title'],
      description: map['description'],
      status: map['status'],
      createdAt: map['created_at'],
    );
  }

  ComplaintModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
    String? status,
    String? createdAt,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
