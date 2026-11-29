import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _loading = false;
  String? _error;
  bool _disposed = false;

  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'invalid-email':
            _error = 'Enter a valid email address';
            break;
          case 'user-not-found':
            _error = 'No account found with this email';
            break;
          case 'wrong-password':
          case 'invalid-credential':
            _error = 'Invalid email or password';
            break;
          case 'email-already-in-use':
            _error = 'This email is already registered';
            break;
          case 'weak-password':
            _error = 'Password is too weak';
            break;
          case 'too-many-requests':
            _error = 'Too many attempts. Please try again later';
            break;
          case 'requires-recent-login':
            _error = 'Please sign in again before changing your password';
            break;
          default:
            _error = e.message ?? 'Authentication failed';
        }
      } else {
        _error = e.toString().replaceFirst('Exception: ', '');
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password, bool remember) =>
      _run(() async {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      });

  Future<bool> signUp(String name, String email, String password) =>
      _run(() async {
        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await credential.user?.updateDisplayName(name);
        await credential.user?.reload();

        final uid = credential.user?.uid;
        if (uid != null) {
          await FirebaseFirestore.instance.collection('users').doc(uid).set({
            'name': name,
            'email': email,
            'phone': '',
            'city': '',
            'updatedAt': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }

        await credential.user?.sendEmailVerification();
      });

  Future<bool> sendCode(String email) => _run(() async {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      });

  Future<bool> verify(String email, String code) => _run(() async {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      });

  Future<void> resend(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<bool> reset(String email, String newPassword) => _run(() async {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
          return;
        }
        await user.updatePassword(newPassword);
      });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}
