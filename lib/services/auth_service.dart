import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => currentUser != null;

  // Sign Up with Email and Password
  FutureOr<String?> signUp({
    required String email,
    required String password,
    required String username,
  }) async
  {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'username': username,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'highScore': 0,
        'gamesPlayed': 0,
      });

      await userCredential.user!.updateDisplayName(username);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign up failed';
    } catch (e) {
      return 'An error occurred';
    }
  }

  // Sign In with Email and Password
  FutureOr<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign in failed';
    } catch (e) {
      return 'An error occurred';
    }
  }

  // Sign Out
  FutureOr<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  // Delete Account
  FutureOr<String?> deleteAccount() async {
    try {
      final user = currentUser;
      if (user != null) {
        // Delete user data from Firestore
        await _firestore.collection('users').doc(user.uid).delete();

        // Delete user account
        await user.delete();
        notifyListeners();
        return null;
      }
      return 'No user logged in';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'Please log in again to delete your account';
      }
      return e.message ?? 'Failed to delete account';
    } catch (e) {
      return 'An error occurred';
    }
  }

  // Update High Score
  FutureOr<void> updateHighScore(int score) async {
    final user = currentUser;
    if (user != null) {
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();
      final currentHighScore = doc.data()?['highScore'] ?? 0;

      if (score > currentHighScore) {
        await docRef.update({'highScore': score});
      }

      await docRef.update({
        'gamesPlayed': FieldValue.increment(1),
      });
    }
  }

  // Get User Data
  FutureOr<Map<String, dynamic>?> getUserData() async {
    final user = currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data();
    }
    return null;
  }
}