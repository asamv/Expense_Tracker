import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/services/database_service.dart';

class ProfileController {
  final ImagePicker _picker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final DatabaseService _dbService = DatabaseService();

  Future<XFile?> pickImage() async {
    return await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
  }

  Future<String> _uploadImage(XFile image, String userId) async {
    final bytes = await image.readAsBytes();
    final ref = _storage.ref().child('profile_pics/$userId.jpg');
    final uploadTask = ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    await uploadTask;
    return await ref.getDownloadURL();
  }

  Future<void> updateProfile({
    required String newName,
    required AuthProvider authProvider,
    XFile? newImage,
  }) async {
    final user = auth.FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('No user logged in');

    String? photoUrl;
    if (newImage != null) {
      photoUrl = await _uploadImage(newImage, user.uid);
    }

    // Prepare update data
    final Map<String, dynamic> updates = {};
    if (newName.isNotEmpty && newName != user.displayName) {
      updates['displayName'] = newName;
    }
    if (photoUrl != null && photoUrl != user.photoURL) {
      updates['photoUrl'] = photoUrl;
    }

    if (updates.isEmpty) return; // Nothing to update

    // Update Firestore
    await _dbService.updateUserProfile(user.uid, updates);

    // Update Firebase Auth profile
    if (updates.containsKey('displayName')) {
      await user.updateDisplayName(updates['displayName']);
    }
    if (updates.containsKey('photoUrl')) {
      await user.updatePhotoURL(updates['photoUrl']);
    }

    // Refresh the local user data in the app
    await authProvider.refreshUser();
  }
}
