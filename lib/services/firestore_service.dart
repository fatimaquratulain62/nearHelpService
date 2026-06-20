import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_model.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';

/// Handles all Firestore CRUD operations for services, bookings, and reviews.
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── SERVICES ─────────────────────────────────────────────

  /// Add a new service (provider only)
  Future<String> addService(ServiceModel service) async {
    final docRef =
        await _firestore.collection('services').add(service.toFirestore());
    return docRef.id;
  }

  /// Update an existing service
  Future<void> updateService(ServiceModel service) async {
    await _firestore
        .collection('services')
        .doc(service.serviceId)
        .update(service.toFirestore());
  }

  /// Delete a service
  Future<void> deleteService(String serviceId) async {
    await _firestore.collection('services').doc(serviceId).delete();
  }

  /// Get all services (real-time stream)
  Stream<List<ServiceModel>> getServicesStream() {
    return _firestore
        .collection('services')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ServiceModel.fromFirestore(doc)).toList());
  }

  /// Get services by category
  Stream<List<ServiceModel>> getServicesByCategory(String category) {
    return _firestore
        .collection('services')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ServiceModel.fromFirestore(doc)).toList());
  }

  /// Get services by provider
  Stream<List<ServiceModel>> getServicesByProvider(String providerId) {
    return _firestore
        .collection('services')
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ServiceModel.fromFirestore(doc)).toList());
  }

  /// Search services by name
  Future<List<ServiceModel>> searchServices(String query) async {
    final queryLower = query.toLowerCase();
    final snapshot = await _firestore.collection('services').get();

    return snapshot.docs
        .map((doc) => ServiceModel.fromFirestore(doc))
        .where((service) =>
            service.name.toLowerCase().contains(queryLower) ||
            service.description.toLowerCase().contains(queryLower) ||
            service.category.toLowerCase().contains(queryLower))
        .toList();
  }

  /// Get a single service by ID
  Future<ServiceModel> getService(String serviceId) async {
    final doc = await _firestore.collection('services').doc(serviceId).get();
    return ServiceModel.fromFirestore(doc);
  }

  // ─── BOOKINGS ─────────────────────────────────────────────

  /// Create a new booking
  Future<String> createBooking(BookingModel booking) async {
    final docRef =
        await _firestore.collection('bookings').add(booking.toFirestore());
    return docRef.id;
  }

  /// Update booking status
  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _firestore
        .collection('bookings')
        .doc(bookingId)
        .update({'status': status});
  }

  /// Get bookings for a customer
  Stream<List<BookingModel>> getCustomerBookings(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromFirestore(doc))
            .toList());
  }

  /// Get bookings for a provider
  Stream<List<BookingModel>> getProviderBookings(String providerId) {
    return _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromFirestore(doc))
            .toList());
  }

  /// Get all bookings (admin)
  Stream<List<BookingModel>> getAllBookings() {
    return _firestore
        .collection('bookings')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromFirestore(doc))
            .toList());
  }

  // ─── REVIEWS ──────────────────────────────────────────────

  /// Add a review
  Future<String> addReview(ReviewModel review) async {
    final docRef =
        await _firestore.collection('reviews').add(review.toFirestore());

    // Update the service's average rating
    await _updateServiceRating(review.serviceId);

    return docRef.id;
  }

  /// Get reviews for a service
  Stream<List<ReviewModel>> getServiceReviews(String serviceId) {
    return _firestore
        .collection('reviews')
        .where('serviceId', isEqualTo: serviceId)
        .where('isApproved', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromFirestore(doc))
            .toList());
  }

  /// Get all reviews (admin moderation)
  Stream<List<ReviewModel>> getAllReviews() {
    return _firestore
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromFirestore(doc))
            .toList());
  }

  /// Approve or reject a review (admin)
  Future<void> moderateReview(String reviewId, bool isApproved) async {
    await _firestore
        .collection('reviews')
        .doc(reviewId)
        .update({'isApproved': isApproved});
  }

  /// Delete a review (admin)
  Future<void> deleteReview(String reviewId) async {
    final doc = await _firestore.collection('reviews').doc(reviewId).get();
    final serviceId = doc.data()?['serviceId'];

    await _firestore.collection('reviews').doc(reviewId).delete();

    // Recalculate average rating
    if (serviceId != null) {
      await _updateServiceRating(serviceId);
    }
  }

  /// Recalculate and update the average rating for a service
  Future<void> _updateServiceRating(String serviceId) async {
    final reviews = await _firestore
        .collection('reviews')
        .where('serviceId', isEqualTo: serviceId)
        .where('isApproved', isEqualTo: true)
        .get();

    if (reviews.docs.isEmpty) {
      await _firestore.collection('services').doc(serviceId).update({
        'averageRating': 0.0,
        'reviewCount': 0,
      });
      return;
    }

    double totalRating = 0;
    for (final doc in reviews.docs) {
      totalRating += (doc.data()['rating'] ?? 0).toDouble();
    }
    final average = totalRating / reviews.docs.length;

    await _firestore.collection('services').doc(serviceId).update({
      'averageRating': average,
      'reviewCount': reviews.docs.length,
    });
  }

  // ─── USERS (ADMIN) ───────────────────────────────────────

  /// Get all providers (for admin approval)
  Stream<List<UserModel>> getProviders() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'provider')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  /// Approve a provider (admin)
  Future<void> approveProvider(String uid) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'isApproved': true});
  }

  /// Reject / remove a provider (admin)
  Future<void> rejectProvider(String uid) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'isApproved': false});
  }

  /// Get all users count by role (for analytics)
  Future<Map<String, int>> getUserCounts() async {
    final snapshot = await _firestore.collection('users').get();
    int customers = 0, providers = 0, admins = 0;
    for (final doc in snapshot.docs) {
      switch (doc.data()['role']) {
        case 'customer':
          customers++;
          break;
        case 'provider':
          providers++;
          break;
        case 'admin':
          admins++;
          break;
      }
    }
    return {'customers': customers, 'providers': providers, 'admins': admins};
  }

  /// Get total counts for analytics
  Future<Map<String, int>> getAnalyticsCounts() async {
    final users = await _firestore.collection('users').get();
    final services = await _firestore.collection('services').get();
    final bookings = await _firestore.collection('bookings').get();
    final reviews = await _firestore.collection('reviews').get();

    return {
      'users': users.docs.length,
      'services': services.docs.length,
      'bookings': bookings.docs.length,
      'reviews': reviews.docs.length,
    };
  }
}
