import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/firestore_service.dart';

/// ViewModel for booking management — create, update status, list bookings.
class BookingViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Filtered bookings by status
  List<BookingModel> getBookingsByStatus(String status) {
    return _bookings.where((b) => b.status == status).toList();
  }

  int get pendingCount =>
      _bookings.where((b) => b.status == BookingStatus.pending).length;
  int get confirmedCount =>
      _bookings.where((b) => b.status == BookingStatus.confirmed).length;
  int get completedCount =>
      _bookings.where((b) => b.status == BookingStatus.completed).length;

  /// Listen to customer's bookings in real time
  void listenToCustomerBookings(String customerId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getCustomerBookings(customerId).listen(
      (bookings) {
        _bookings = bookings;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load bookings.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Listen to provider's bookings in real time
  void listenToProviderBookings(String providerId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getProviderBookings(providerId).listen(
      (bookings) {
        _bookings = bookings;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load bookings.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Listen to all bookings (admin)
  void listenToAllBookings() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getAllBookings().listen(
      (bookings) {
        _bookings = bookings;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load bookings.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Create a new booking
  Future<bool> createBooking(BookingModel booking) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.createBooking(booking);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create booking.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Confirm a booking (provider)
  Future<bool> confirmBooking(String bookingId) async {
    try {
      await _firestoreService.updateBookingStatus(
          bookingId, BookingStatus.confirmed);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to confirm booking.';
      notifyListeners();
      return false;
    }
  }

  /// Complete a booking
  Future<bool> completeBooking(String bookingId) async {
    try {
      await _firestoreService.updateBookingStatus(
          bookingId, BookingStatus.completed);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to complete booking.';
      notifyListeners();
      return false;
    }
  }

  /// Cancel a booking
  Future<bool> cancelBooking(String bookingId) async {
    try {
      await _firestoreService.updateBookingStatus(
          bookingId, BookingStatus.cancelled);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to cancel booking.';
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
