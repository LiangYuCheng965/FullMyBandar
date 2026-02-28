import 'package:firebase_auth/firebase_auth.dart';
import 'app_state.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  FirebaseAuth? get _auth => AppState.firebaseAvailable ? FirebaseAuth.instance : null;

  /// Whether user is currently signed in
  bool get isSignedIn {
    if (AppState.useMockData) return true; // Auto-login in mock mode
    return _auth?.currentUser != null;
  }

  /// Current user display name
  String get currentUserName {
    if (AppState.useMockData) return 'Officer Admin';
    return _auth?.currentUser?.displayName ?? _auth?.currentUser?.email ?? 'Officer';
  }

  /// Current user email
  String get currentUserEmail {
    if (AppState.useMockData) return 'admin@mbjb.gov.my';
    return _auth?.currentUser?.email ?? '';
  }

  /// Stream auth state changes
  Stream<bool> get authStateChanges {
    if (AppState.useMockData) return Stream.value(true);
    return _auth!.authStateChanges().map((user) => user != null);
  }

  /// Sign in with email and password
  Future<String?> signIn(String email, String password) async {
    if (AppState.useMockData) return null; // Success

    try {
      await _auth!.signInWithEmailAndPassword(email: email, password: password);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'invalid-email':
          return 'Invalid email format.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return e.message ?? 'Authentication failed.';
      }
    } catch (e) {
      return 'Authentication failed: $e';
    }
  }

  /// Sign out
  Future<void> signOut() async {
    if (AppState.useMockData) return;
    await _auth?.signOut();
  }

  /// Create a new officer account (admin only)
  Future<String?> createOfficer(String email, String password, String name) async {
    if (AppState.useMockData) return null;

    try {
      final cred = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.updateDisplayName(name);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Failed to create account.';
    }
  }
}
