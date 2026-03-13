import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload an image and get the download URL
  Future<String?> uploadImage(File imageFile, String path) async {
    try {
      // Create a reference to the location you want to upload to in Firebase Storage
      Reference storageReference = _storage.ref().child(path);
      
      // Upload the file
      UploadTask uploadTask = storageReference.putFile(imageFile);
      
      // Wait for the upload to complete
      TaskSnapshot snapshot = await uploadTask;
      
      // Get the download URL
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
}
