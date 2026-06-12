import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/repo/profile_repo.dart';

class FirebaseProfileRepo implements ProfileRepo {
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  @override
  Future<ProfileUser?> fetchUserProfile(String uid) async {
    try {
      //get user doc from firestore
      final userDoc = await firebaseFirestore.collection("users").doc(uid).get();

      if (userDoc.exists) {
        final userData = userDoc.data();

        if (userData != null) {
          //fetch followers and following
          final followers=List<String>.from(userData['followers'] ?? []);
          final following=List<String>.from(userData['following'] ?? []);

          return ProfileUser(
            uid: uid,
            email: userData["email"],
            name: userData["name"],
            bio: userData["bio"] ?? "",
            followers: followers,
            following: following,
            profileImageUrl: userData["profileImageUrl"].toString(),
/* ?? ""   why this is a dead code ?

profileImageUrl: userData["profileImageUrl"].toString() /* ?? "" */

and why VS Code says ?? "" would be dead code.

Because toString() never returns null

When you write:

userData["profileImageUrl"].toString()

the result is always a String.

Examples:

null.toString()      // "null"
123.toString()       // "123"
"hello".toString()   // "hello"

So after .toString(), Dart knows the value is a non-null String.

Therefore:

userData["profileImageUrl"].toString() ?? ""

is equivalent to:

"someString" ?? ""

The right side ("") can never be reached, making it dead code.

But there's another issue

If profileImageUrl is missing or null in Firestore:

userData["profileImageUrl"] == null

then:

userData["profileImageUrl"].toString()

becomes:

"null"

(the literal string "null"), which is usually not what you want.

Better approach

Use:

profileImageUrl: userData["profileImageUrl"] ?? "",

or

profileImageUrl: userData["profileImageUrl"]?.toString() ?? "",

The second version is the safest:

profileImageUrl: userData["profileImageUrl"]?.toString() ?? "",

because:

If the field exists → convert it to String.
If it's null → use "".
You never get the unwanted "null" string.

So I'd recommend:

profileImageUrl: userData["profileImageUrl"]?.toString() ?? "",*/
          );
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateProfile(ProfileUser updatedProfile) async {
    try {
      await firebaseFirestore.collection("users").doc(updatedProfile.uid).update({
        'bio': updatedProfile.bio,
        'profileImageUrl': updatedProfile.profileImageUrl,
      });

      //convert updated profile to json to store in firebase
    } catch (e) {
      throw (Exception(e));
    }
  }


  @override
  Future<void> toggleFollow(String currentUserId, String targetUserId)async {
    try{
//get current user doc

final currentUserDoc=
                      await firebaseFirestore.collection("users").doc(currentUserId).get();

  //get target user doc
final targetUserDoc=
                      await firebaseFirestore.collection("users").doc(targetUserId).get();

                      //make sure both of them exists
if(currentUserDoc.exists && targetUserDoc.exists){
final currentUserData=currentUserDoc.data();
final targetUserData=targetUserDoc.data();

//check current and target suer data
if(currentUserData!=null && targetUserData!=null){
  final List<String> currentFollowing =
      List<String>.from(currentUserData['following'] ?? []);

      //check if the current user is already follwoing  the target user or not 
      if(currentFollowing.contains(targetUserId)){
        //unfollow
        await firebaseFirestore.collection("users").doc(currentUserId).update({
          'following': FieldValue.arrayRemove([targetUserId])
        });
        await firebaseFirestore.collection("users").doc(targetUserId).update({
          'followers': FieldValue.arrayRemove([currentUserId])
        });
      }
      else{
        //follow
        await firebaseFirestore.collection("users").doc(currentUserId).update({
          'following': FieldValue.arrayUnion([targetUserId])}
          );
          await firebaseFirestore.collection("users").doc(targetUserId).update({
            'followers': FieldValue.arrayUnion([currentUserId])
          });

      }



}

}


    }
    catch(e){


    }
  }
}
