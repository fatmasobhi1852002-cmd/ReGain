import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

enum SocialProvider { google, facebook, apple }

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
    if (_loading) return false;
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
          case 'operation-not-allowed':
            _error = 'This sign-in provider is not enabled for ReGain.';
            break;
          case 'account-exists-with-different-credential':
            _error =
                'Sign in with the method you originally used for this email.';
            break;
          case 'popup-closed-by-user':
          case 'web-context-canceled':
          case 'sign-in-cancelled':
            _error = 'Sign-in was cancelled.';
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

  Future<bool> signInWithSocial(SocialProvider provider) => _run(() async {
        final auth = FirebaseAuth.instance;
        final UserCredential credential;
        switch (provider) {
          case SocialProvider.google:
            if (kIsWeb) {
              credential = await auth.signInWithPopup(GoogleAuthProvider());
            } else {
              final account = await GoogleSignIn().signIn();
              if (account == null) {
                throw FirebaseAuthException(code: 'sign-in-cancelled');
              }
              final tokens = await account.authentication;
              credential = await auth.signInWithCredential(
                GoogleAuthProvider.credential(
                  idToken: tokens.idToken,
                  accessToken: tokens.accessToken,
                ),
              );
            }
          case SocialProvider.facebook:
            if (kIsWeb) {
              credential = await auth.signInWithPopup(FacebookAuthProvider());
            } else {
              if (!const bool.fromEnvironment('FACEBOOK_NATIVE_ENABLED')) {
                throw FirebaseAuthException(
                  code: 'facebook-not-configured',
                  message: 'Facebook sign-in is unavailable in this build.',
                );
              }
              final result = await FacebookAuth.instance.login();
              final token = result.accessToken;
              if (result.status == LoginStatus.cancelled) {
                throw FirebaseAuthException(code: 'sign-in-cancelled');
              }
              if (result.status != LoginStatus.success || token == null) {
                throw FirebaseAuthException(
                  code: 'facebook-sign-in-failed',
                  message: 'Facebook sign-in failed. Please try again.',
                );
              }
              credential = await auth.signInWithCredential(
                FacebookAuthProvider.credential(token.token),
              );
            }
          case SocialProvider.apple:
            final apple = AppleAuthProvider()
              ..addScope('email')
              ..addScope('name');
            credential = kIsWeb
                ? await auth.signInWithPopup(apple)
                : await auth.signInWithProvider(apple);
        }
        final user = credential.user;
        if (user == null) return;
        final firestore = FirebaseFirestore.instance;
        final profile = firestore.collection('users').doc(user.uid);
        await firestore.runTransaction((transaction) async {
          if ((await transaction.get(profile)).exists) return;
          transaction.set(profile, {
            'name': user.displayName ?? '',
            'email': user.email ?? '',
            'phone': '',
            'city': '',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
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
