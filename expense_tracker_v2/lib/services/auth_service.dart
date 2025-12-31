import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:expense_tracker_v2/models/user.dart' as my_user;

class AuthService {
  static const String _clientId =
      '404244925498-ut1erio87gq715dsa5irhbirl94pntul.apps.googleusercontent.com';

  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  Future<my_user.User?> signInWithGoogle() async {
    try {
      GoogleSignInAccount? googleUser;
      GoogleSignInAuthentication? googleAuth;

      if (kIsWeb) {
        // Web sign-in
        googleUser = await GoogleSignIn(
          clientId: _clientId,
          scopes: ['email', 'profile', 'openid'],
        ).signIn();

        if (googleUser == null) return null;

        googleAuth = await googleUser.authentication;
      } else {
        // Android/iOS sign-in
        googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return null;

        googleAuth = await googleUser.authentication;
      }

      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      return my_user.User(
        id: userCredential.user!.uid,
        email: userCredential.user!.email ?? "",
        displayName: userCredential.user!.displayName,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      print("LOG: Login Error: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

}
