import 'dart:typed_data';

abstract class StorageRepo {
  //upload profile images oon mobile platforms
Future<String?> uploadProfileImageMobile(String path, String fileName);


  //upload profile images oon web platforms
Future<String?> uploadProfileImageWeb(Uint8List fileBytes, String fileName);


  //upload post  images oon mobile platforms
Future<String?> uploadPostImageMobile(String path, String fileName);


  //upload post  images oon web platforms
Future<String?> uploadPostImageWeb(Uint8List fileBytes, String fileName);
}