import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => currentUser != null && currentUser!.emailVerified;

  Future<String?> signUp(String email, String password, String name, String university) async {
    try {
      if (email.isEmpty || password.isEmpty || name.isEmpty || university.isEmpty) {
        return 'Please fill all fields';
      }
      
      if (password.length < 6) {
        return 'Password must be at least 6 characters';
      }
      
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      await result.user!.sendEmailVerification();
      
      UserModel userModel = UserModel(
        uid: result.user!.uid,
        email: email,
        name: name,
        university: university,
      );
      
      await _firestore.collection('users').doc(result.user!.uid).set(userModel.toMap());
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          return 'The password provided is too weak.';
        case 'email-already-in-use':
          return 'The account already exists for that email.';
        case 'invalid-email':
          return 'The email address is not valid.';
        default:
          return e.message ?? 'An error occurred during signup';
      }
    } catch (e) {
      return 'An unexpected error occurred: ${e.toString()}';
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return 'Please enter email and password';
      }
      
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (!result.user!.emailVerified) {
        await _auth.signOut();
        return 'Please verify your email before signing in';
      }
      
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No user found for that email.';
        case 'wrong-password':
          return 'Wrong password provided.';
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        default:
          return e.message ?? 'An error occurred during login';
      }
    } catch (e) {
      return 'An unexpected error occurred: ${e.toString()}';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<UserModel?> getUserData() async {
    if (currentUser == null) return null;
    
    DocumentSnapshot doc = await _firestore.collection('users').doc(currentUser!.uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }
}