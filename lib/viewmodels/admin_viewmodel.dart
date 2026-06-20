import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/review_model.dart';
import '../services/firestore_service.dart';
import '../services/seed_service.dart';

/// ViewModel for admin operations — user management, review moderation, analytics.
class AdminViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final SeedService _seedService = SeedService();

  List<UserModel> _providers = [];
  List<ReviewModel> _reviews = [];
  Map<String, int> _analytics = {};
  Map<String, int> _userCounts = {};
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<UserModel> get providers => _providers;
  List<UserModel> get pendingProviders =>
      _providers.where((p) => !p.isApproved).toList();
  List<UserModel> get approvedProviders =>
      _providers.where((p) => p.isApproved).toList();
  List<ReviewModel> get reviews => _reviews;
  Map<String, int> get analytics => _analytics;
  Map<String, int> get userCounts => _userCounts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Listen to all providers (for approval dashboard)
  void listenToProviders() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getProviders().listen(
      (providers) {
        _providers = providers;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load providers.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Listen to all reviews for moderation
  void listenToReviews() {
    _firestoreService.getAllReviews().listen(
      (reviews) {
        _reviews = reviews;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load reviews.';
        notifyListeners();
      },
    );
  }

  /// Load analytics data
  Future<void> loadAnalytics() async {
    _isLoading = true;
    notifyListeners();

    try {
      _analytics = await _firestoreService.getAnalyticsCounts();
      _userCounts = await _firestoreService.getUserCounts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load analytics.';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Approve a provider
  Future<bool> approveProvider(String uid) async {
    try {
      await _firestoreService.approveProvider(uid);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to approve provider.';
      notifyListeners();
      return false;
    }
  }

  /// Reject a provider
  Future<bool> rejectProvider(String uid) async {
    try {
      await _firestoreService.rejectProvider(uid);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to reject provider.';
      notifyListeners();
      return false;
    }
  }

  /// Approve a review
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

  /// Delete a review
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

  /// Seed sample data — creates Firebase Auth accounts + Firestore data.
  /// The admin will be temporarily signed out during seeding (other accounts get created),
  /// so we save their email and re-sign them in at the end.
  Future<bool> seedData(String adminPassword) async {
    _isLoading = true;
    notifyListeners();

    final adminEmail = FirebaseAuth.instance.currentUser?.email;

    try {
      await _seedService.seedAll();

      // Re-sign in as admin since creating users signs out the current user
      if (adminEmail != null) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: adminEmail,
          password: adminPassword,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Try to re-sign in admin even on partial failure
      if (adminEmail != null) {
        try {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: adminEmail,
            password: adminPassword,
          );
        } catch (_) {}
      }
      _errorMessage = 'Seeding error: ${e.toString()}';
      _isLoading = false;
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
