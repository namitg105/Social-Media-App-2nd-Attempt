import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/comment.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/post.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/repos/post_repo.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_states.dart';
import 'package:social_media_app_2nd_attempt/features/storage/domain/storage_repo.dart';

class PostCubit extends Cubit<PostsStates> {
  final PostRepo postRepo;
  final StorageRepo storageRepo;

  PostCubit({required this.postRepo, required this.storageRepo}) : super(PostsInitial());

  //create a new post
Future<void> createPost(Post post, {String? imagePath, Uint8List? imageBytes}) async {
    String? imageUrl;

    try {
      //handle image upload for mobile platforms (using file path)
      if (imagePath != null) {
        emit(PostsLoading());
        imageUrl = await storageRepo.uploadPostImageMobile(imagePath, post.postId);
      }
      //handle image upload for web  platforms (using file bytes)
      else if (imageBytes != null) {
        emit(PostsLoading());
        imageUrl = await storageRepo.uploadPostImageWeb(imageBytes, post.postId);
      }

      //  give imageurl to our post
      final newPost = post.copyWith(imageUrl: imageUrl);

      //create post in the backend
      postRepo.createPost(newPost);

      //refetch all the posts 
      await fetchAllPosts();
    } catch (e) {
      emit(PostsError("Failed to create post: $e"));
    }
  }

  //fetch all posts
Future<void> fetchAllPosts() async {
    try {
      emit(PostsLoading());
      final posts = await postRepo.fetchAllPosts();
      emit(PostsLoaded(posts));
    } catch (e) {
      emit(PostsError("Failed to fetch posts: $e"));
    }
  }

  //delete post
  Future<void> deletePost(String postId) async {
    try {
      await postRepo.deletePost(postId);
      // // Optionally, you can refetch posts after deletion
      // await fetchAllPosts();
    } catch (e) {
      emit(PostsError("Failed to delete post: $e"));
    }
}

//toggle like on a post
Future<void> toggleLikePost(String postId,String userId) async {
  try{

await postRepo.toggleLikePost(postId, userId);

// fetchAllPosts();
  }
  catch(e){
emit(PostsError("Failed to toggle like: $e"));
  }
}


//add a comment to a psot


Future<void> addComment(String postId,Comment comment) async {
  try{
    await  postRepo.addComment(postId, comment);

   await   fetchAllPosts();
  }
catch(e){
emit(PostsError("Failed to add comment: $e"));
}


}
//delete a comment from a post
Future<void> deleteComment(String postId,String commentId) async {
  try{
   await  postRepo.deleteComment(postId, commentId);

   await  fetchAllPosts();
  }
catch(e){
emit(PostsError("Failed to delete comment: $e"));
}
}
}