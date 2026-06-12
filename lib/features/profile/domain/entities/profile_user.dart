import 'package:social_media_app_2nd_attempt/features/auth/domain/entities/app_user.dart';

class ProfileUser extends AppUser {
  final String bio;
  final String profileImageUrl;
  final List<String>followers;
  final List<String>following;


  ProfileUser({
    required super.uid,
    required super.email,
    required super.name,
    required this.bio,
    required this.profileImageUrl, required this.followers, required this.following,
  });


  //method to update profile user
  ProfileUser copyWith({String? newBio,String? newProfileImageUrl,List<String>? newFollwers ,List<String>? newFollwing}){
    return ProfileUser(
      uid: uid,
      email: email,
      name: name,
      bio: newBio ?? bio,
      profileImageUrl: newProfileImageUrl ?? profileImageUrl,
      followers: newFollwers ?? followers,
      following: newFollwing ?? following
    );
  }

  //convert profile user to json
  Map<String,dynamic> toJson(){
    return {
      "uid":uid,
      "email":email,
      "name":name,
      "bio":bio,
      "profileImageUrl":profileImageUrl,
      'followers':followers,
      'following':following
    };
  }

  //convert json to profile user
  factory ProfileUser.fromJson(Map<String,dynamic> json){
    return ProfileUser(
      uid: json["uid"],
      email: json["email"],
      name: json["name"],
      bio: json["bio"] ?? "",//bio and profile Image  would be null when they register/login in our firestore because w didnt asked them there 
      profileImageUrl: json["profileImageUrl"] ?? "",
      followers: List<String>.from(json['followers']??[]),
      following: List<String>.from(json['following']??[])
    );
  }
}
