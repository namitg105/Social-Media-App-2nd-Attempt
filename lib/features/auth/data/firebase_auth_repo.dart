import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app_2nd_attempt/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app_2nd_attempt/features/auth/domain/repos/auth_repo.dart';

class FirebaseAuthRepo implements AuthRepo {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  @override
  Future<AppUser?> loginWithEmailPassword(String email, String password) async {
    try {
      //attempt sign in
      print("Attempting Firebase login...");
      UserCredential userCredential = await firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);
      print("Firebase login successful");

//before when we created our AppUsser ,we only had userid and email , but now we have the profile info for the user , 
//so we fetch that aslo 

//fetch user doc form firestore
DocumentSnapshot userDoc=await firebaseFirestore.collection("users").doc(userCredential.user!.uid).get();

      //once we are signed in , create our user
      AppUser user = AppUser(
        uid: userCredential.user!.uid,
        email: email,
        name:userDoc['name'],
      );

     
      //return Appuser
      return user;
    }
    //catch any errors
    catch (e) {
      print("Firebase login error: $e");
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<AppUser?> registerWithEmailPassword(
    String name,
    String email,
    String password,
  ) async {
    try {
      //attempt sign up
      UserCredential userCredential = await firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);
      //once we are signed up , create our user
      AppUser user = AppUser(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
      );

       //save user data to firestore
      await firebaseFirestore
          .collection("users")
          .doc(user.uid)
          .set(user.toJson());


      //return Appuser
      return user;
    } catch (e) {
      throw Exception('Register failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    //return AppUser? because maybe no user is logged in.

    try {
      //get currently logged in user from firebase
      final currentFirebaseUser = firebaseAuth.currentUser;
      /*This is NOT async.
No await needed.
Why?
Because Firebase already stores the current user in memory.
Simply reads:
Who is currently signed in?
*/

      //no user logged in
      if (currentFirebaseUser == null) {
        return null;
      }

      //fetch user doc form firestore
DocumentSnapshot userDoc=await firebaseFirestore.collection("users").doc(currentFirebaseUser.uid).get();

//check if userDoc exists
if(!userDoc.exists){
  return null;
}

      // user exists
      return AppUser(
        uid: currentFirebaseUser.uid,
        email: currentFirebaseUser.email!,
        name: userDoc['name'],
      );
    } catch (e) {
      throw Exception('Get current user failed: $e');
    }
  }
}
