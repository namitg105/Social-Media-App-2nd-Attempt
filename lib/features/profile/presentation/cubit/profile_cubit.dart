import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/repo/profile_repo.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_states.dart';
import 'package:social_media_app_2nd_attempt/features/storage/domain/storage_repo.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo profileRepo;
  final StorageRepo storageRepo;

  ProfileCubit({required this.profileRepo, required this.storageRepo}) : super(ProfileInitial());

  //fetch user profile using repo -> useful for loading user for single profile for profile pages(2:10)
Future<void> fetchUserProfile(String uid) async {
    try {
      emit(ProfileLoading());
      final user = await profileRepo.fetchUserProfile(uid);
      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(ProfileError("User not found"));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }


//return user profile given uid ->useful or loading many profiles for posts
Future<ProfileUser?> getUserProfile(String uid) async {
    try {
      return await profileRepo.fetchUserProfile(uid);
    } catch (e) {
      // Handle error if needed
      return null;
    }
  }

  //update bio and or profile picture
Future<void> updateProfile({
    required String uid, //gonna req it to know which user we are updating
    String? newBio,
    Uint8List? imageWebBytes,
    String? imageMobilePath
  }) async {
    emit(ProfileLoading());
    try {
      //fetch current profile first
      final currentUser = await profileRepo.fetchUserProfile(uid);
      if (currentUser == null) {
        emit(ProfileError("Failed to fetch user for profile update"));
        return;
        /*
reason for return here->Even though you checked for null, you didn't stop the function.

So Dart sees:

currentUser.copyWith(...)

and says:

"Wait, what if currentUser is null? You emitted an error state, but you didn't return."

That's why you get:

The method 'copyWith' can't be unconditionally invoked because the receiver can be 'null'.
Fix 1 (best) */
      }

      //profile picture update
      String? imageDownloadUrl;

      //ensure there is an image
      if(imageWebBytes != null || imageMobilePath != null){
        //for mobile
        if(imageMobilePath != null){
        //upload
          imageDownloadUrl=await storageRepo.uploadProfileImageMobile(imageMobilePath, uid);
        }
        else if(imageWebBytes != null){
                  //for web
          imageDownloadUrl=await storageRepo.uploadProfileImageWeb(imageWebBytes, uid);
        }

        if(imageDownloadUrl==null){
          emit(ProfileError("Failed to upload image"));
          return ;
        }
        

      }


      //update new profile (create updated profile )
      final updatedProfile = currentUser.copyWith(newBio: newBio ?? currentUser.bio,
      newProfileImageUrl: imageDownloadUrl ?? currentUser.profileImageUrl);

      //update in profile repo
      await profileRepo.updateProfile(updatedProfile);

      //refetch the updated profile
      await fetchUserProfile(updatedProfile.uid);
       
 /*why not profilerepo.fetchuserprofile()  

      In the video
await fetchUserProfile(uid);

This calls the method inside the same cubit:

Future<void> fetchUserProfile(String uid) async {
  ...
  emit(ProfileLoaded(user));
}

So after updating, it fetches the latest profile and emits ProfileLoaded again.

In your code
await profileRepo.fetchUserProfile(updatedProfile.uid);

This only fetches the user from the repository.

It does not emit a new state.

The returned value is also being ignored.

So this line:

await profileRepo.fetchUserProfile(updatedProfile.uid);

doesn't update the UI by itself.

If your cubit has a method like this:
Future<void> fetchUserProfile(String uid) async {
  final user = await profileRepo.fetchUserProfile(uid);

  if (user != null) {
    emit(ProfileLoaded(user));
  }
}

then after updating you should do:

await fetchUserProfile(updatedProfile.uid);

Another option

Since you already have the updated profile:

final updatedProfile = currentUser.copyWith(...);

await profileRepo.updateProfile(updatedProfile);

emit(ProfileLoaded(updatedProfile));

This avoids an extra database read altogether.

Many developers prefer this if they know the update succeeded.

So:

await profileRepo.fetchUserProfile(uid) → just gets data from Firestore/repository.
await fetchUserProfile(uid) → gets data and emits a new state.
emit(ProfileLoaded(updatedProfile)) → no refetch; immediately updates the UI with the updated object.
 */  

/*here  uid and updated profile.uid are same 

beacuse
final currentUser = await profileRepo.fetchUserProfile(uid);

Suppose:

uid = "abc123"

Then currentUser is the profile of user "abc123".

Now:

final updatedProfile = currentUser.copyWith(
  newBio: newBio ?? currentUser.bio,
);

Your copyWith method is:

ProfileUser copyWith({
  String? newBio,
  String? newProfileImageUrl,
}) {
  return ProfileUser(
    uid: uid,              // same uid
    email: email,
    name: name,
    bio: newBio ?? bio,
    profileImageUrl: newProfileImageUrl ?? profileImageUrl,
  );
}

Notice:

uid: uid

The uid is copied unchanged.

So:

currentUser.uid == updatedProfile.uid

is true.

And therefore:

await fetchUserProfile(uid);

and

await fetchUserProfile(updatedProfile.uid);

will fetch the exact same user.

Many people still write:

await fetchUserProfile(updatedProfile.uid);

because it makes it clear that they're fetching the profile they just updated, but functionally it's the same as:

await fetchUserProfile(uid);

in your implementation. */
    } catch (e) {
      emit(ProfileError("Error updating profile: $e"));
    }
  }


//toggle follow/unfollow
Future<void> toggleFollow(String currentUserId, String targetUserId) async {
    try {
      await profileRepo.toggleFollow(currentUserId, targetUserId);
      // refetch the profile to update the UI
     // await fetchUserProfile(targetUserId); 2:57:56
    } catch (e) {
      emit(ProfileError("Error toggling follow: $e"));
    }
  }
}
