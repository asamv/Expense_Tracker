import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:expense_tracker_v2/models/user.dart' as my_user;
import 'package:expense_tracker_v2/services/auth_service.dart';
import 'package:expense_tracker_v2/services/database_service.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();
  final NotificationService _notificationService = NotificationService();
  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? '404244925498-ut1erio87gq715dsa5irhbirl94pntul.apps.googleusercontent.com' : null,
  );

  my_user.User? _currentUser;
  bool _isLoading = true;

  my_user.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  void initialize() {
    _firebaseAuth.authStateChanges().listen((firebase_auth.User? fbUser) async {
      if (fbUser != null) {
        _currentUser = await _dbService.getUser(fbUser.uid);
        if (_currentUser == null) {
          final newUser = my_user.User(
            id: fbUser.uid,
            email: fbUser.email ?? "",
            displayName: fbUser.displayName,
            photoUrl: fbUser.photoURL,
            createdAt: DateTime.now(),
          );
          await _dbService.updateUserProfile(fbUser.uid, newUser.toMap());
          _currentUser = newUser;
        }
        // Correctly register the device for push notifications
        await _notificationService.registerDeviceForUser(fbUser.uid);
      } else {
        _currentUser = null;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      await _firebaseAuth.signInWithCredential(credential);
    } catch (e) {
      debugPrint("Login Error: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  Future<void> refreshUser() async {
    if (_currentUser != null) {
      _currentUser = await _dbService.getUser(_currentUser!.id);
      notifyListeners();
    }
  }
}
