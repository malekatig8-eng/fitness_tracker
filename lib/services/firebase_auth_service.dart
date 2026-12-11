import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  FirebaseAuthService._();

  static final FirebaseAuthService instance = FirebaseAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _requireUser(credential.user);
  }

  Future<User> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = _requireUser(credential.user);
    await user.updateDisplayName(displayName.trim());
    await user.reload();
    return _requireUser(_auth.currentUser);
  }

  Future<void> signOut() => _auth.signOut();

  User _requireUser(User? user) {
    if (user == null) {
      throw StateError('Firebase Authentication returned no user.');
    }
    return user;
  }
}
