class UserAddress {
  final String id;
  final String nickname;
  final String city;
  final String neighborhood;
  final String street;
  final String notes;
  final bool isDefault;
  final DateTime createdAt;

  UserAddress({
    required this.id,
    required this.nickname,
    required this.city,
    required this.neighborhood,
    required this.street,
    this.notes = '',
    this.isDefault = false,
    DateTime? createdAt,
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
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'])
          : DateTime.now(),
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
      'createdAt': createdAt.millisecondsSinceEpoch,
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
