import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../services/firestore_service.dart';

/// ViewModel for service listing, search, and CRUD operations.
class ServiceViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ServiceModel> _services = [];
  List<ServiceModel> _filteredServices = [];
  ServiceModel? _selectedService;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  // Available service categories
  static const List<String> categories = [
    'All',
    'Plumbing',
    'Cleaning',
    'Electrical',
    'Renovation',
    'Gardening',
    'Tech Repair',
    'Painting',
    'Moving',
    'Tutoring',
    'Other',
  ];

  // Getters
  List<ServiceModel> get services => _filteredServices;
  List<ServiceModel> get allServices => _services;
  ServiceModel? get selectedService => _selectedService;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  /// Stream all services and listen for real-time updates
  void listenToServices() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getServicesStream().listen(
      (services) {
        _services = services;
        _applyFilters();
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load services.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Stream services for a specific provider
  void listenToProviderServices(String providerId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getServicesByProvider(providerId).listen(
      (services) {
        _services = services;
        _filteredServices = services;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load your services.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Set the selected service for detail view
  void selectService(ServiceModel service) {
    _selectedService = service;
    notifyListeners();
  }

  /// Clear service selection
  void clearSelection() {
    _selectedService = null;
    notifyListeners();
  }

  /// Search services by query string
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Filter by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  /// Apply both search and category filters
  void _applyFilters() {
    _filteredServices = _services.where((service) {
      // Category filter
      final matchesCategory =
          _selectedCategory == 'All' || service.category == _selectedCategory;

      // Search query filter
      final queryLower = _searchQuery.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          service.name.toLowerCase().contains(queryLower) ||
          service.description.toLowerCase().contains(queryLower) ||
          service.category.toLowerCase().contains(queryLower) ||
          service.providerName.toLowerCase().contains(queryLower);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  /// Add a new service (provider)
  Future<bool> addService(ServiceModel service) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.addService(service);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add service.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update a service (provider)
  Future<bool> updateService(ServiceModel service) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.updateService(service);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update service.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete a service
  Future<bool> deleteService(String serviceId) async {
    try {
      await _firestoreService.deleteService(serviceId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete service.';
      notifyListeners();
      return false;
    }
  }

  /// Get a single service by ID
  Future<ServiceModel?> getService(String serviceId) async {
    try {
      return await _firestoreService.getService(serviceId);
    } catch (e) {
      _errorMessage = 'Failed to load service.';
      notifyListeners();
      return null;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
