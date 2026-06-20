import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a review left by a customer for a service.
class ReviewModel {
  final String reviewId;
  final String serviceId;
  final String customerId;
  final String customerName;
  final double rating;
  final String comment;
  final bool isApproved; // Admin moderation flag
  final DateTime createdAt;

  ReviewModel({
    required this.reviewId,
    required this.serviceId,
    required this.customerId,
    required this.customerName,
    required this.rating,
    required this.comment,
    this.isApproved = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create ReviewModel from Firestore document snapshot
  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      reviewId: doc.id,
      serviceId: data['serviceId'] ?? '',
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      comment: data['comment'] ?? '',
      isApproved: data['isApproved'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert ReviewModel to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'serviceId': serviceId,
      'customerId': customerId,
      'customerName': customerName,
      'rating': rating,
      'comment': comment,
      'isApproved': isApproved,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
