import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a profile image to Firebase Storage and returns the download URL.
  Future<String> uploadProfileImage(String uid, File imageFile) async {
    try {
      final extension = path.extension(imageFile.path);
      final fileName = '$uid$extension';
      final ref = _storage.ref().child('profiles').child(fileName);
      
      final uploadTask = await ref.putFile(imageFile);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }
}
