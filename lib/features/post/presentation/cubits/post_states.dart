import 'package:social_media_app_2nd_attempt/features/post/domain/entities/post.dart';

abstract class PostsStates {}

//initial
class PostsInitial extends PostsStates {}

//loading
class PostsLoading extends PostsStates {}


//uploading
class PostsUploading extends PostsStates {}
//error
class PostsError extends PostsStates {
  final String message;

  PostsError(this.message);
}

//loaded
class PostsLoaded extends PostsStates {
  final List<Post> posts;

  PostsLoaded(this.posts);
}