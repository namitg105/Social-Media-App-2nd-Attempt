import 'package:social_media_app_2nd_attempt/features/post/domain/entities/comment.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/post.dart';

abstract class PostRepo {
Future<List<Post>> fetchAllPosts();
Future<List<Post>>fetchPostsByUserId(String userId);
Future<void> createPost(Post post);
Future<void> deletePost(String postId);
Future<void> toggleLikePost(String postId,String userId);

Future<void> addComment(String postId,Comment comment);
Future<void> deleteComment(String postId,String commentId );
}