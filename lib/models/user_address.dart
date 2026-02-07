class UserAddress {
  final String id;
  final String nickname;
  final String city;
  final String neighborhood;
  final String street;
  final String notes;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserAddress({
    required this.id,
    required this.nickname,
    required this.city,
    required this.neighborhood,
    required this.street,
    this.notes = '',
    this.isDefault = false,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      id: json['id'] ?? '',
      nickname: json['nickname'] ?? '',
      city: json['city'] ?? '',
      neighborhood: json['neighborhood'] ?? '',
      street: json['street'] ?? '',
      notes: json['notes'] ?? '',
      isDefault: json['isDefault'] ?? false,
      createdAt: json['createdAt'] != null 
          ? (json['createdAt'] is String 
              ? DateTime.parse(json['createdAt'])
              : DateTime.fromMillisecondsSinceEpoch(json['createdAt']))
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? (json['updatedAt'] is String 
              ? DateTime.parse(json['updatedAt'])
              : DateTime.fromMillisecondsSinceEpoch(json['updatedAt']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nickname': nickname,
      'city': city,
      'neighborhood': neighborhood,
      'street': street,
      'notes': notes,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  UserAddress copyWith({
    String? id,
    String? nickname,
    String? city,
    String? neighborhood,
    String? street,
    String? notes,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserAddress(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      city: city ?? this.city,
      neighborhood: neighborhood ?? this.neighborhood,
      street: street ?? this.street,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get fullAddress {
    final parts = <String>[];
    if (street.isNotEmpty) parts.add(street);
    if (neighborhood.isNotEmpty) parts.add(neighborhood);
    if (city.isNotEmpty) parts.add(city);
    if (notes.isNotEmpty) parts.add('($notes)');
    return parts.join(', ');
  }
  
  Map<String, dynamic> toFirestore() {
    return {
      'nickname': nickname,
      'city': city,
      'neighborhood': neighborhood,
      'street': street,
      'notes': notes,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  String get shortAddress {
    if (street.isNotEmpty) return '$street, $neighborhood';
    return '$neighborhood, $city';
  }

  @override
  String toString() {
    return fullAddress;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserAddress && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
