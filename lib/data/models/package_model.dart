class PackageModel {
  final int? id;
  final String name;
  final int speed; // in Mbps
  final double price;

  PackageModel({
    this.id,
    required this.name,
    required this.speed,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'speed': speed,
      'price': price,
    };
  }

  factory PackageModel.fromMap(Map<String, dynamic> map) {
    return PackageModel(
      id: map['id'],
      name: map['name'],
      speed: map['speed'],
      price: map['price'] is int ? (map['price'] as int).toDouble() : map['price'],
    );
  }

  PackageModel copyWith({
    int? id,
    String? name,
    int? speed,
    double? price,
  }) {
    return PackageModel(
      id: id ?? this.id,
      name: name ?? this.name,
      speed: speed ?? this.speed,
      price: price ?? this.price,
    );
  }
}
