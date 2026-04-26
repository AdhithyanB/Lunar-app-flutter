// lib/features/auth/providers/auth_provider.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';

// ── Auth state stream ─────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ── Firestore user profile stream ─────────────────────────────────────────────
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final authAsync = ref.watch(authStateProvider);
  return authAsync.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((doc) => doc.exists ? UserModel.fromMap(doc.data()!) : null);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Auth state ────────────────────────────────────────────────────────────────
class AuthState {
  final bool isLoading;
  final String? error;
  final String? verificationId;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.verificationId,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    String? verificationId,
  }) =>
      AuthState(
        isLoading:      isLoading      ?? this.isLoading,
        error:          error,
        verificationId: verificationId ?? this.verificationId,
      );
}

// ── Auth notifier ─────────────────────────────────────────────────────────────
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  final FirebaseAuth      _auth      = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Send OTP ──────────────────────────────────────────────────────────────
  Future<void> sendOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
            debugPrint('Auto-verified successfully');
          } catch (e) {
            debugPrint('Auto-verify error: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('OTP failed: ${e.code} — ${e.message}');
          String msg = 'Verification failed. Try again.';
          if (e.code == 'invalid-phone-number') msg = 'Invalid phone number.';
          if (e.code == 'too-many-requests')    msg = 'Too many attempts. Try later.';
          if (e.code == 'app-not-authorized')   msg = 'App not authorized. Check SHA-1 in Firebase.';
          state = state.copyWith(isLoading: false, error: msg);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('OTP sent. VerificationId: $verificationId');
          state = state.copyWith(
            isLoading: false,
            verificationId: verificationId,
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          state = state.copyWith(verificationId: verificationId);
        },
      );
    } catch (e) {
      debugPrint('sendOtp error: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // ── Verify OTP ────────────────────────────────────────────────────────────
  Future<String?> verifyOtp(String otp) async {
    if (state.verificationId == null) {
      state = state.copyWith(error: 'Session expired. Please resend OTP.');
      return null;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: state.verificationId!,
        smsCode: otp,
      );
      final result = await _auth.signInWithCredential(credential);
      final uid = result.user?.uid;
      debugPrint('OTP verified. UID: $uid');
      state = state.copyWith(isLoading: false);
      return uid;
    } on FirebaseAuthException catch (e) {
      debugPrint('OTP verify failed: ${e.code}');
      String msg = 'Invalid OTP. Try again.';
      if (e.code == 'invalid-verification-code') msg = 'Wrong OTP. Try again.';
      if (e.code == 'session-expired')           msg = 'OTP expired. Resend OTP.';
      state = state.copyWith(isLoading: false, error: msg);
      return null;
    } catch (e) {
      debugPrint('verifyOtp error: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  // ── Save user profile ─────────────────────────────────────────────────────
  Future<bool> saveUserProfile({
    required String uid,
    required String name,
    required String phone,
    String email   = '',
    String address = '',
    String city    = '',
    String pincode = '',
  }) async {
    if (uid.isEmpty) {
      state = state.copyWith(error: 'Invalid session. Please login again.');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final data = <String, dynamic>{
        'uid':       uid,
        'name':      name,
        'email':     email,
        'phone':     phone,
        'address':   address,
        'city':      city,
        'pincode':   pincode,
        'role':      'customer',
        'isBlocked': false,
        'createdAt': FieldValue.serverTimestamp(),
      };

      debugPrint('Saving to Firestore uid: $uid');

      await _firestore
          .collection('users')
          .doc(uid)
          .set(data, SetOptions(merge: true));

      debugPrint('Saved successfully!');
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      debugPrint('saveUserProfile error: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ── Check if profile is complete (has name) ───────────────────────────────
  Future<bool> profileExists(String uid) async {
    if (uid.isEmpty) return false;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return false;
      final data = doc.data();
      if (data == null) return false;
      // Profile is complete only if name AND address are filled
      final name    = (data['name']    as String? ?? '').trim();
      final address = (data['address'] as String? ?? '').trim();
      debugPrint('profileExists check — name: "$name" address: "$address"');
      return name.isNotEmpty && address.isNotEmpty;
    } catch (e) {
      debugPrint('profileExists error: $e');
      return false;
    }
  }

  // ── Sign out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      state = const AuthState(); // Clear state first
      await _auth.signOut();
      debugPrint('Signed out successfully');
    } catch (e) {
      debugPrint('signOut error: $e');
      state = const AuthState();
    }
  }

  void clearError() => state = state.copyWith(error: null);
}
