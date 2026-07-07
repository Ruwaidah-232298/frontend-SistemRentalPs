/// Model untuk Pelanggan (Customer)
class Customer {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final int totalRental;
  final double totalSpent;
  final String membershipLevel; // bronze, silver, gold
  final DateTime createdAt;
  final DateTime updatedAt;

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    required this.totalRental,
    required this.totalSpent,
    required this.membershipLevel,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parse dari JSON response API
  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      totalRental: json['total_rental'] as int? ?? 0,
      totalSpent: double.tryParse(json['total_spent'].toString()) ?? 0.0,
      membershipLevel: json['membership_level'] as String? ?? 'bronze',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Convert ke JSON untuk API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'total_rental': totalRental,
      'total_spent': totalSpent,
      'membership_level': membershipLevel,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Copy with untuk update field tertentu
  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    int? totalRental,
    double? totalSpent,
    String? membershipLevel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      totalRental: totalRental ?? this.totalRental,
      totalSpent: totalSpent ?? this.totalSpent,
      membershipLevel: membershipLevel ?? this.membershipLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'Customer(id: $id, name: $name, phone: $phone, membership: $membershipLevel)';
}
