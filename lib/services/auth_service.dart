// Firebase temporarily disabled
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mock User class for demo mode
class User {
  final String uid;
  final String? email;
  final String? displayName;
  
  User({required this.uid, this.email, this.displayName});
  
  // Convert to JSON for storage
  Map<String, String?> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
    };
  }
  
  // Create from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['uid'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
    );
  }
}

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal() {
    _loadUserFromPreferences();
  }

  // Firebase temporarily disabled
  // final FirebaseAuth _auth = FirebaseAuth.instance;
  // final GoogleSignIn _googleSignIn = GoogleSignIn();
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mock user for demo mode
  User? _mockUser;

  // Get current user
  User? get currentUser => _mockUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => Stream.value(_mockUser);
  
  // Load user from SharedPreferences
  Future<void> _loadUserFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('user_uid');
    final email = prefs.getString('user_email');
    final displayName = prefs.getString('user_displayName');
    
    if (uid != null) {
      _mockUser = User(
        uid: uid,
        email: email,
        displayName: displayName,
      );
    }
  }
  
  // Save user to SharedPreferences
  Future<void> _saveUserToPreferences(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_uid', user.uid);
    if (user.email != null) {
      await prefs.setString('user_email', user.email!);
    }
    if (user.displayName != null) {
      await prefs.setString('user_displayName', user.displayName!);
    }
  }
  
  // Clear user from SharedPreferences
  Future<void> _clearUserFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_uid');
    await prefs.remove('user_email');
    await prefs.remove('user_displayName');
  }

  // Sign in with email and password (Demo mode)
  Future<User?> signInWithEmailPassword(String email, String password) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock sign in - always succeeds in demo mode
      _mockUser = User(
        uid: 'demo_user_${email.hashCode}',
        email: email,
        displayName: email.split('@')[0],
      );
      
      // Save to SharedPreferences
      await _saveUserToPreferences(_mockUser!);
      
      return _mockUser;
    } catch (e) {
      throw Exception('Failed to sign in: ${e.toString()}');
    }
  }

  // Sign up with email and password (Demo mode)
  Future<User?> signUpWithEmailPassword(
      String email, String password, String displayName) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock sign up - always succeeds in demo mode
      _mockUser = User(
        uid: 'demo_user_${email.hashCode}',
        email: email,
        displayName: displayName,
      );
      
      // Save to SharedPreferences
      await _saveUserToPreferences(_mockUser!);
      
      return _mockUser;
    } catch (e) {
      throw Exception('Failed to sign up: ${e.toString()}');
    }
  }

  // Sign in with Google (Demo mode)
  Future<User?> signInWithGoogle() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock Google sign in
      _mockUser = User(
        uid: 'demo_google_user',
        email: 'demo@google.com',
        displayName: 'Demo Google User',
      );
      
      // Save to SharedPreferences
      await _saveUserToPreferences(_mockUser!);
      
      return _mockUser;
    } catch (e) {
      throw Exception('Failed to sign in with Google: ${e.toString()}');
    }
  }

  // Sign out (Demo mode)
  Future<void> signOut() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockUser = null;
      
      // Clear from SharedPreferences
      await _clearUserFromPreferences();
    } catch (e) {
      throw Exception('Failed to sign out: ${e.toString()}');
    }
  }

  // Reset password (Demo mode)
  Future<void> resetPassword(String email) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      // In demo mode, just pretend it worked
    } catch (e) {
      throw Exception('Failed to reset password: ${e.toString()}');
    }
  }
}
