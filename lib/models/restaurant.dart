class Restaurant {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String coverImage;
  final double rating;
  final int deliveryTime;
  final double deliveryFee;
  final String cuisine;
  final String address;
  final bool isOpen;
  final List<String> categories;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? phone;
  final double? latitude;
  final double? longitude;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.coverImage,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.cuisine,
    required this.address,
    required this.isOpen,
    required this.categories,
    this.facebookUrl,
    this.instagramUrl,
    this.phone,
    this.latitude,
    this.longitude,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      coverImage: json['coverImage'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      deliveryTime: json['deliveryTime'] ?? 30,
      deliveryFee: (json['deliveryFee'] ?? 0.0).toDouble(),
      cuisine: json['cuisine'] ?? '',
      address: json['address'] ?? '',
      isOpen: json['isOpen'] ?? true,
      categories: List<String>.from(json['categories'] ?? []),
      facebookUrl: json['facebookUrl'],
      instagramUrl: json['instagramUrl'],
      phone: json['phone'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'coverImage': coverImage,
      'rating': rating,
      'deliveryTime': deliveryTime,
      'deliveryFee': deliveryFee,
      'cuisine': cuisine,
      'address': address,
      'isOpen': isOpen,
      'categories': categories,
      'facebookUrl': facebookUrl,
      'instagramUrl': instagramUrl,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
