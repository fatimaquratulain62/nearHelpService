import 'package:cloud_firestore/cloud_firestore.dart';

/// Booking status values
class BookingStatus {
  static const String pending = 'pending';
  static const String confirmed = 'confirmed';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
}

/// Represents a booking made by a customer for a service.
class BookingModel {
  final String bookingId;
  final String serviceId;
  final String serviceName;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final DateTime dateTime;
  final String status;
  final String? notes;
  final double amount;
  final String paymentStatus;
  final DateTime createdAt;

  BookingModel({
    required this.bookingId,
    required this.serviceId,
    required this.serviceName,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.dateTime,
    this.status = BookingStatus.pending,
    this.notes,
    this.amount = 0.0,
    this.paymentStatus = 'unpaid',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create BookingModel from Firestore document snapshot
  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      bookingId: doc.id,
      serviceId: data['serviceId'] ?? '',
      serviceName: data['serviceName'] ?? '',
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      providerId: data['providerId'] ?? '',
      providerName: data['providerName'] ?? '',
      dateTime: (data['dateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? BookingStatus.pending,
      notes: data['notes'],
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: data['paymentStatus'] ?? 'unpaid',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert BookingModel to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'customerId': customerId,
      'customerName': customerName,
      'providerId': providerId,
      'providerName': providerName,
      'dateTime': Timestamp.fromDate(dateTime),
      'status': status,
      'notes': notes,
      'amount': amount,
      'paymentStatus': paymentStatus,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy with updated fields
  BookingModel copyWith({
    String? status,
    DateTime? dateTime,
    String? notes,
    double? amount,
    String? paymentStatus,
  }) {
    return BookingModel(
      bookingId: bookingId,
      serviceId: serviceId,
      serviceName: serviceName,
      customerId: customerId,
      customerName: customerName,
      providerId: providerId,
      providerName: providerName,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      amount: amount ?? this.amount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt,
    );
  }
}
