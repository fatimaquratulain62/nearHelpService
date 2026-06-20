// App-wide constants for NearHelp.

class AppConstants {
  // App info
  static const String appName = 'NearHelp';
  static const String appVersion = '1.0.0';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String bookingsCollection = 'bookings';
  static const String reviewsCollection = 'reviews';
  static const String chatsCollection = 'chats';

  // User roles
  static const String roleCustomer = 'customer';
  static const String roleProvider = 'provider';
  static const String roleAdmin = 'admin';

  // Default map center (San Francisco)
  static const double defaultLat = 37.7749;
  static const double defaultLng = -122.4194;

  // Map uses OpenStreetMap via flutter_map — no API key needed
}
