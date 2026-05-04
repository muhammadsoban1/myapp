// lib/features/shared/presentation/providers/auth_provider.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/features/shared/auth/restaurant_model.dart';
import 'package:myapp/features/shared/auth/user_model.dart';

enum AuthStatus {
  idle,
  loading,
  customerAuthenticated,
  restaurantAuthenticated,
  adminAuthenticated,
  pendingApproval,
  error,
}

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _adminDomain = '@cravify.admin.com';

  AuthStatus _status = AuthStatus.idle;
  String? _errorMsg;
  UserModel? _currentUser;
  RestaurantModel? _currentRestaurant;

  // ── Getters ─────────────────────────────────────
  AuthStatus get status => _status;
  String? get errorMessage => _errorMsg;
  UserModel? get currentUser => _currentUser;
  RestaurantModel? get currentRestaurant => _currentRestaurant;
  bool get isLoading => _status == AuthStatus.loading;

  // ════════════════════════════════════════════════
  // CUSTOMER LOGIN
  // ════════════════════════════════════════════════
  Future<void> customerLogin(String email, String password) async {
    _setStatus(AuthStatus.loading);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final doc = await _db.collection('users').doc(cred.user!.uid).get();

      if (!doc.exists) {
        await _auth.signOut();
        _setError('Account data nahi mila. Pehle register karo.');
        return;
      }

      final role = doc.data()!['role'] as String? ?? '';
      if (role != 'customer') {
        await _auth.signOut();
        _setError('Ye login sirf customers ke liye hai.');
        return;
      }

      _currentUser = UserModel.fromMap(doc.data()!);
      _setStatus(AuthStatus.customerAuthenticated);
    } on FirebaseAuthException catch (e) {
      _setError(_mapError(e.code));
    } catch (_) {
      _setError('Login fail hui. Internet check karo aur dobara try karo.');
    }
  }

  // ════════════════════════════════════════════════
  // CUSTOMER REGISTER
  // ════════════════════════════════════════════════
  Future<void> customerRegister({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required int age,
  }) async {
    _setStatus(AuthStatus.loading);
    User? firebaseUser;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      firebaseUser = cred.user;

      if (firebaseUser == null) {
        _setError('User create nahi hua. Dobara try karo.');
        return;
      }

      await firebaseUser.updateDisplayName(name);

      final user = UserModel(
        uid: firebaseUser.uid,
        name: name,
        email: email.trim(),
        phone: phone,
        gender: gender,
        dateOfBirth: dateOfBirth,
        age: age,
        role: 'customer',
        createdAt: DateTime.now(),
      );

      await _db.collection('users').doc(firebaseUser.uid).set(user.toMap());

      _currentUser = user;
      _setStatus(AuthStatus.customerAuthenticated);
    } on FirebaseAuthException catch (e) {
      _setError(_mapError(e.code));
    } catch (_) {
      // Rollback — agar Firestore fail hua toh Auth user delete karo
      if (firebaseUser != null) {
        try {
          await firebaseUser.delete();
        } catch (_) {}
      }
      _setError('Registration fail hui. Internet check karo aur dobara try karo.');
    }
  }

  // ════════════════════════════════════════════════
  // RESTAURANT LOGIN
  // ════════════════════════════════════════════════
  Future<void> restaurantLogin(String email, String password) async {
    _setStatus(AuthStatus.loading);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final doc = await _db
          .collection('restaurants')
          .doc(cred.user!.uid)
          .get();

      if (!doc.exists) {
        await _auth.signOut();
        _setError('Restaurant account nahi mila. Pehle register karo.');
        return;
      }

      _currentRestaurant = RestaurantModel.fromMap(doc.data()!);

      // 🔒 ADMIN APPROVAL GATE
      if (!_currentRestaurant!.isApproved) {
        await _auth.signOut();
        _currentRestaurant = null;
        _setStatus(AuthStatus.pendingApproval);
        return;
      }

      _setStatus(AuthStatus.restaurantAuthenticated);
    } on FirebaseAuthException catch (e) {
      _setError(_mapError(e.code));
    } catch (_) {
      _setError('Login fail hui. Dobara try karo.');
    }
  }

  // ════════════════════════════════════════════════
  // RESTAURANT REGISTER
  // ════════════════════════════════════════════════
  Future<void> restaurantRegister({
    required String ownerName,
    required String restaurantName,
    required String cnic,
    required String email,
    required String password,
    required String phone,
    required String address,
    required String city,
    required String cuisineType,
  }) async {
    _setStatus(AuthStatus.loading);
    User? firebaseUser;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      firebaseUser = cred.user;

      if (firebaseUser == null) {
        _setError('Account create nahi hua. Dobara try karo.');
        return;
      }

      final restaurant = RestaurantModel(
        uid: firebaseUser.uid,
        ownerName: ownerName,
        restaurantName: restaurantName,
        cnic: cnic,
        email: email.trim(),
        phone: phone,
        address: address,
        city: city,
        cuisineType: cuisineType,
        isApproved: false,
        createdAt: DateTime.now(),
      );

      await _db
          .collection('restaurants')
          .doc(firebaseUser.uid)
          .set(restaurant.toMap());

      await _auth.signOut();
      _setStatus(AuthStatus.pendingApproval);
    } on FirebaseAuthException catch (e) {
      _setError(_mapError(e.code));
    } catch (_) {
      if (firebaseUser != null) {
        try {
          await firebaseUser.delete();
        } catch (_) {}
      }
      _setError('Registration fail hui. Internet check karo aur dobara try karo.');
    }
  }

  // ════════════════════════════════════════════════
  // ADMIN LOGIN
  // ════════════════════════════════════════════════
  Future<void> adminLogin(String email, String password) async {
    _setStatus(AuthStatus.loading);
    try {
      if (!email.trim().endsWith(_adminDomain)) {
        _setError('Sirf @cravify.admin.com domain allow hai.');
        return;
      }

      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      _setStatus(AuthStatus.adminAuthenticated);
    } on FirebaseAuthException catch (e) {
      _setError(_mapError(e.code));
    } catch (_) {
      _setError('Admin login fail. Dobara try karo.');
    }
  }

  // ════════════════════════════════════════════════
  // LOGOUT
  // ════════════════════════════════════════════════
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    _currentRestaurant = null;
    _setStatus(AuthStatus.idle);
  }

  // ── Private Helpers ──────────────────────────────
  void _setStatus(AuthStatus s) {
    _status = s;
    _errorMsg = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMsg = msg;
    _status = AuthStatus.error;
    notifyListeners();
  }

  void clearError() {
    _errorMsg = null;
    _status = AuthStatus.idle;
    notifyListeners();
  }

  String _mapError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Koi account nahi mila is email se.';
      case 'wrong-password':
        return 'Password galat hai.';
      case 'invalid-credential':
        return 'Email ya password galat hai.';
      case 'email-already-in-use':
        return 'Ye email already registered hai. Login karo.';
      case 'weak-password':
        return 'Password kam se kam 6 characters ka hona chahiye.';
      case 'too-many-requests':
        return 'Bahut zyada attempts. Thodi der baad try karo.';
      case 'network-request-failed':
        return 'Internet check karo.';
      case 'invalid-email':
        return 'Email format sahi nahi hai.';
      case 'user-disabled':
        return 'Ye account disable kar diya gaya hai.';
      default:
        return 'Kuch error aa gaya. Dobara try karo.';
    }
  }
}
