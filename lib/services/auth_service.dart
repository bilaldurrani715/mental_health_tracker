import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';

class AuthUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool isEmailVerified;
  
  AuthUser({
    required this.uid, 
    this.email, 
    this.displayName, 
    this.photoUrl,
    this.isEmailVerified = false,
  });

  factory AuthUser.fromFirebase(fb.User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isEmailVerified: user.emailVerified,
    );
  }
}

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: '499430802870-57c0gk9c9n47qht063vka3ioainl77j8.apps.googleusercontent.com',
  );
  
  // Stream to track auth state changes
  Stream<AuthUser?> get user => _auth.authStateChanges().map((fbUser) => 
    fbUser != null ? AuthUser.fromFirebase(fbUser) : null
  );

  // Reload user to get latest isEmailVerified status from Firebase
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  // Get current verified status
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  // Send verification email link
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      debugPrint('Send Verification Error: $e');
      rethrow;
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      debugPrint('Reset Password Error: $e');
      rethrow;
    }
  }

  // Sign in with email and password
  Future<AuthUser?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      return credential.user != null ? AuthUser.fromFirebase(credential.user!) : null;
    } catch (e) {
      debugPrint('Sign In Error: $e');
      rethrow;
    }
  }

  // Sign up with email and password
  Future<AuthUser?> signUp(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      return credential.user != null ? AuthUser.fromFirebase(credential.user!) : null;
    } catch (e) {
      debugPrint('Sign Up Error: $e');
      rethrow;
    }
  }

  // Sign in with Google
  Future<AuthUser?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User cancelled the sign-in

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final fb.AuthCredential credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final fb.UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user != null ? AuthUser.fromFirebase(userCredential.user!) : null;
    } catch (e) {
      debugPrint('Google Sign In Error: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      debugPrint('Sign Out Error: $e');
    }
  }
}
