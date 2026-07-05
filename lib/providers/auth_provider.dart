import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  String? _verificationId;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _initAuth();
  }

  void _initAuth() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        _currentUser = UserModel.fromFirebaseUser(user);
        notifyListeners();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  // ========== Sign up with email ==========
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.updateDisplayName(displayName);
      await userCredential.user?.sendEmailVerification();

      _currentUser = UserModel.fromFirebaseUser(userCredential.user!);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_handleAuthException(e));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ========== Sign in with email ==========
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _currentUser = UserModel.fromFirebaseUser(userCredential.user!);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_handleAuthException(e));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ========== Phone Login ==========
  Future<void> verifyPhoneNumber(String phoneNumber) async {
    _setLoading(true);
    _clearError();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final userCredential = await _auth.signInWithCredential(credential);
          _currentUser = UserModel.fromFirebaseUser(userCredential.user!);
          _setLoading(false);
        } catch (e) {
          _setError(e.toString());
          _setLoading(false);
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        _setError(_handleAuthException(e));
        _setLoading(false);
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _setLoading(false);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _setLoading(false);
      },
    );
  }

  // ========== Verify OTP code ==========
  Future<bool> verifyOTP(String smsCode) async {
    if (_verificationId == null) {
      _setError('Verification ID not found');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      _currentUser = UserModel.fromFirebaseUser(userCredential.user!);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_handleAuthException(e));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ========== Sign out ==========
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _auth.signOut();
      _currentUser = null;
    } catch (e) {
      _setError(e.toString());
    }
    _setLoading(false);
  }

  // ========== Update profile ==========
  Future<bool> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
      }

      _currentUser = UserModel.fromFirebaseUser(user);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ========== Send password recovery email==========
  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_handleAuthException(e));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ========== Firebase error management ==========
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak. Please use at least 8 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'invalid-verification-code':
        return 'Invalid verification code. Please try again.';
      case 'invalid-verification-id':
        return 'Verification session expired. Please request a new code.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
