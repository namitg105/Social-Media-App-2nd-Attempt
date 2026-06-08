/*
 PROFILE STATES
 */

import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';

abstract class ProfileState {}

//initial
class ProfileInitial extends ProfileState {}

//loading ..
class ProfileLoading extends ProfileState {}

//loaded
class ProfileLoaded extends ProfileState {
  //if we have a profile that's loaded then we should be able to store that here
final ProfileUser profileUser;

  ProfileLoaded(this.profileUser);

}

//error
class ProfileError extends ProfileState {
  final String errorMessage;
  ProfileError(this.errorMessage);
}