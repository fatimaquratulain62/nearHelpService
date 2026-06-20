import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/firestore_service.dart';

/// ViewModel for review operations — listing, adding, and moderating reviews.
class ReviewViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Average rating of loaded reviews
  double get averageRating {
    if (_reviews.isEmpty) return 0;
    final total = _reviews.fold<double>(0, (sum, r) => sum + r.rating);
    return total / _reviews.length;
  }

  /// Listen to reviews for a specific service
  void listenToServiceReviews(String serviceId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getServiceReviews(serviceId).listen(
      (reviews) {
        _reviews = reviews;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load reviews.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Listen to all reviews (admin moderation)
  void listenToAllReviews() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getAllReviews().listen(
      (reviews) {
        _reviews = reviews;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load reviews.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Add a new review (customer)
  Future<bool> addReview(ReviewModel review) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.addReview(review);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to submit review.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Approve a review (admin)
  Future<bool> approveReview(String reviewId) async {
    try {
      await _firestoreService.moderateReview(reviewId, true);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to approve review.';
      notifyListeners();
      return false;
    }
  }

  /// Reject a review (admin)
  Future<bool> rejectReview(String reviewId) async {
    try {
      await _firestoreService.moderateReview(reviewId, false);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to reject review.';
      notifyListeners();
      return false;
    }
  }

  /// Delete a review (admin)
  Future<bool> deleteReview(String reviewId) async {
    try {
      await _firestoreService.deleteReview(reviewId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete review.';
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
