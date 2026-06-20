import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a service offered by a provider.
class ServiceModel {
  final String serviceId;
  final String providerId;
  final String providerName;
  final String name;
  final String description;
  final String category;
  final double price;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final bool isAvailable;
  final double averageRating;
  final int reviewCount;
  final DateTime createdAt;

  ServiceModel({
    required this.serviceId,
    required this.providerId,
    required this.providerName,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    this.isAvailable = true,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create ServiceModel from Firestore document snapshot
  factory ServiceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceModel(
      serviceId: doc.id,
      providerId: data['providerId'] ?? '',
      providerName: data['providerName'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'],
      isAvailable: data['isAvailable'] ?? true,
      averageRating: (data['averageRating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert ServiceModel to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'providerId': providerId,
      'providerName': providerName,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy with updated fields
  ServiceModel copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    double? latitude,
    double? longitude,
    String? imageUrl,
    bool? isAvailable,
    double? averageRating,
    int? reviewCount,
  }) {
    return ServiceModel(
      serviceId: serviceId,
      providerId: providerId,
      providerName: providerName,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt,
    );
  }
}
