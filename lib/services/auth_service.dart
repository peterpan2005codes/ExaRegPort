import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'storage_service.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final StorageService _storageService = StorageService.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // STUDENT ACCOUNT CREATION
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user!;

    try {
      await user.updateDisplayName(name.trim());

      await _db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': normalizedEmail,
        'role': 'student',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Avoid leaving an Auth account behind when profile creation fails.
      try {
        await user.delete();
      } catch (_) {
        // Preserve the original Firestore/profile error for the caller.
      }
      rethrow;
    }

    return credential;
  }

  // LOGIN
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  // GET USER PROFILE
  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();

    return doc.data();
  }

  // VERIFY ADMIN ROLE
  Future<bool> isAdmin(User user) async {
    final profile = await getProfile(user.uid);

    return profile != null &&
        profile['role'] == 'admin' &&
        profile['email']?.toString().trim().toLowerCase() ==
            user.email?.trim().toLowerCase();
  }

  // Verify whether the entered email matches the signed-in account.
  bool matchesSignedInEmail(String email) {
    return _auth.currentUser?.email?.trim().toLowerCase() ==
        email.trim().toLowerCase();
  }

  // LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Firebase Account Deletion
  Future<void> deleteAccount(User user, String password) async {
    final email = user.email;

    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-email',
        message: 'Account email is unavailable.',
      );
    }

    // STEP 1: Re-authenticate before deleting the Firebase account.
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await user.reauthenticateWithCredential(credential);

    // STEP 2: Delete the student's Firestore records.
    await _storageService.deleteUserData(user.uid);

    // STEP 3: Finally delete Firebase Authentication account.
    await user.delete();
  }
}
