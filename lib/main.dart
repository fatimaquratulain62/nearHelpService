import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/service_viewmodel.dart';
import 'viewmodels/booking_viewmodel.dart';
import 'viewmodels/review_viewmodel.dart';
import 'viewmodels/chat_viewmodel.dart';
import 'viewmodels/admin_viewmodel.dart';

/// Entry point for the NearHelp app.
/// Initializes Firebase, ensures an admin account exists, then starts the app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Ensure admin account exists on first launch
  await _ensureAdminAccount();

  runApp(const NearHelpApp());
}

/// Creates the default admin account if it doesn't exist yet.
Future<void> _ensureAdminAccount() async {
  const adminEmail = 'admin@nearhelp.com';
  const adminPassword = 'Admin@1234';
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  // Save current user (might be null on first launch)
  final currentUser = auth.currentUser;

  try {
    // Try to create the admin auth account
    final credential = await auth.createUserWithEmailAndPassword(
      email: adminEmail,
      password: adminPassword,
    );
    // Write admin profile to Firestore
    await firestore.collection('users').doc(credential.user!.uid).set({
      'uid': credential.user!.uid,
      'name': 'Admin User',
      'email': adminEmail,
      'role': 'admin',
      'phone': '',
      'photoUrl': '',
      'isApproved': true,
      'createdAt': Timestamp.now(),
    });
    // Sign out so the login screen shows
    await auth.signOut();
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      // Admin account already exists — nothing to do
      // Re-sign in as original user if there was one
      if (currentUser != null) {
        // They're already signed in, no action needed
      }
    }
  } catch (_) {
    // Silently ignore other errors during bootstrap
  }
}

/// Root widget that wraps the app with all providers.
class NearHelpApp extends StatelessWidget {
  const NearHelpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth ViewModel — manages authentication state
        ChangeNotifierProvider(create: (_) => AuthViewModel()..initialize()),

        // Service ViewModel — manages service listing and CRUD
        ChangeNotifierProvider(create: (_) => ServiceViewModel()),

        // Booking ViewModel — manages bookings
        ChangeNotifierProvider(create: (_) => BookingViewModel()),

        // Review ViewModel — manages reviews
        ChangeNotifierProvider(create: (_) => ReviewViewModel()),

        // Chat ViewModel — manages real-time messaging
        ChangeNotifierProvider(create: (_) => ChatViewModel()),

        // Admin ViewModel — manages admin operations
        ChangeNotifierProvider(create: (_) => AdminViewModel()),
      ],
      child: const App(),
    );
  }
}
