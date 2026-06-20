import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

/// Handles all Firebase Authentication operations.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently signed-in Firebase user
  User? get currentUser => _auth.currentUser;

  /// Register a new user with email, password, name, and role
  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    // Create Firebase Auth user
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;

    // Create user document in Firestore
    final userModel = UserModel(
      uid: user.uid,
      name: name,
      email: email,
      role: role,
      isApproved: role != 'provider', // Providers need admin approval
    );

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(userModel.toFirestore());

    return userModel;
  }

  /// Sign in with email and password
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Fetch user profile from Firestore
    return await getUserProfile(credential.user!.uid);
  }

  /// Sign in with Google
  Future<UserModel?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // User cancelled

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user!;

    // Check if user already exists in Firestore
    final doc = await _firestore.collection('users').doc(user.uid).get();

    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }

    // New Google user — return null so the app can show role selection
    return null;
  }

  /// Create Firestore profile for a Google-signed-in user after role selection
  Future<UserModel> createGoogleUserProfile({
    required String uid,
    required String name,
    required String email,
    required String role,
  }) async {
    final userModel = UserModel(
      uid: uid,
      name: name,
      email: email,
      role: role,
      isApproved: role != 'provider',
    );

    await _firestore
        .collection('users')
        .doc(uid)
        .set(userModel.toFirestore());

    return userModel;
  }

  /// Fetch user profile from Firestore
  Future<UserModel> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw Exception('User profile not found');
    }
    return UserModel.fromFirestore(doc);
  }

  /// Update user profile
  Future<void> updateUserProfile(UserModel user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .update(user.toFirestore());
  }

  /// Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Send password reset email
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
