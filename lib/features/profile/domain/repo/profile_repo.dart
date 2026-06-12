/*
define diff operations for profile
 */

import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';

abstract class ProfileRepo {
  Future<ProfileUser?> fetchUserProfile(String uid);
  Future<void> updateProfile(ProfileUser updatedProfile);
  Future<void>toggleFollow(String currentUserId, String targetUserId);
}
