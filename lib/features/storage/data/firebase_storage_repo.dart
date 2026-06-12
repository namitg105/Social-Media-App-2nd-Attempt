import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:social_media_app_2nd_attempt/features/storage/domain/storage_repo.dart';

class FirebaseStorageRepo implements StorageRepo{
  final FirebaseStorage storage =FirebaseStorage.instance;

//PROFILE PICTURES-> UPLOAD PROFILE PICTURES TO STORAGE
  //mobile platforms
@override
Future<String?> uploadProfileImageMobile(String path, String fileName){
return _uploadFile(path, fileName, "profile_images");
}


  //web platforms
@override
Future<String?> uploadProfileImageWeb(Uint8List fileBytes, String fileName){
  return _uploadFileBytes(fileBytes, fileName, "profile_images");
  }

//pOST PICTURES-> UPLOAD POST PICTURES TO STORAGE
@override
Future<String?> uploadPostImageWeb(Uint8List fileBytes, String fileName)async{
  return _uploadFileBytes(fileBytes, fileName, "post_images");

}


@override
Future<String?> uploadPostImageMobile(String path, String fileName)async{
return _uploadFile(path, fileName, "post_images");

}





/*
HELPER METHODS -TO UPLOAD FILES TO STORAGE
*/
//MOBILE PLATFORMS (FILES)
Future<String?> _uploadFile(String path, String fileName, String folder)async{
  try{
//get file using path
final file=File(path
);

//create storage reference to storage location
final storageRef=storage.ref().child('$folder/$fileName');

//upload
final uploadTask=await storageRef.putFile(file);
/*what is uploadTask?
An UploadTask represents the actual active upload operation itself. When you trigger an upload by calling a method like putFile(), Firebase starts a background task and returns this object.

The primary job of the UploadTask is to give you operational control over the stream of data being sent to the server.

Key Capabilities: It allows you to pause, resume, or cancel the upload midway through its execution.

Asynchronous Nature: Because it implements Future, you can use await uploadTask to pause your code execution until the entire file is fully uploaded to Firebase Storage. */
/*what is taskSnapshot?
 A TaskSnapshot is an immutable, read-only object that gives you state and progress information about the upload at a single point in time.

Instead of controlling the journey, the snapshot reports on it.

Key Properties: It contains vital metadata such as bytesTransferred (how much data has left the device), totalByteCount (the complete file size), and the current execution state (e.g., whether it is running, paused, or successfully completed).

Post-Upload Reference: Once the UploadTask finishes, it returns a final TaskSnapshot. You look inside this final snapshot's storage reference (taskSnapshot.ref) to request the public web URL via getDownloadURL() so you can save that link in your database.*/
//get image download url
final downloadUrl= await uploadTask.ref.getDownloadURL();

return downloadUrl;

  }catch(e){
return null;

  }
}


//WEB PLATFORMS (BYTES)
Future<String?> _uploadFileBytes(Uint8List fileBytes,String fileName, String folder)async{
  try{


//create storage reference to storage location
final storageRef=storage.ref().child('$folder/$fileName');

//upload
final uploadTask=await storageRef.putData(fileBytes);

//get image download url
final downloadUrl= await uploadTask.ref.getDownloadURL();

return downloadUrl;

  }catch(e){
return null;

  }
}


}