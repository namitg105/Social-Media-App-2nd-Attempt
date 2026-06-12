import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/comment.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/post.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/repos/post_repo.dart';

class FirebasePostRepo implements PostRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // store the posts in a collection called 'Posts'
  final CollectionReference postsCollection = FirebaseFirestore.instance.collection('Posts');
  @override
Future<void> createPost(Post post) async {
    try {
      await postsCollection.doc(post.postId).set(post.toJson());
    } catch (e) {
      throw Exception("Error creating post: $e");
    }
  }

  @override
Future<void> deletePost(String postId) async {
    try {
      await postsCollection.doc(postId).delete();
    } catch (e) {
      throw Exception("Error deleting post: $e");
    }
  }

 @override
Future<List<Post>> fetchAllPosts() async {
    try {
          //get all the posts with most recent posts at the top
      final postsSnapshot = await postsCollection.orderBy("timestamp", descending: true).get();

      //convert each firestore document from json -> list of posts
      final List<Post> allPosts = postsSnapshot.docs
          .map((doc) => 
          Post.fromJson
          (doc.data() as Map<String, dynamic>))
          .toList();

      return allPosts;
    
    } catch (e) {
      throw Exception("Error fetching  posts: $e");
      }
  }

  @override
Future<List<Post>> fetchPostsByUserId(String userId) async {
    try {
    //fetch posts snapshot with this uid ;
     final postsSnapshot = await postsCollection.where('userId',isEqualTo: userId).get();

     //convert these firestore docs from json-> list of posts
     final userPosts=postsSnapshot.docs.map((doc)=> Post.fromJson(doc.data() as Map<String,dynamic>)).toList();

     return userPosts;
    } catch (e) {
      throw Exception("Error fetching  posts by user: $e");
    }
  }
@override
Future<void> toggleLikePost(String postId,String userId)async{
try{
//get the post document from firestore
final postDoc= await postsCollection.doc(postId).get();

if(postDoc.exists){
final post=Post.fromJson(postDoc.data() as Map<String,dynamic>);

//check if user has already liked the post
final hasLiked=post.likes.contains(userId);

//update the likes list
if(hasLiked){
post.likes.remove(userId);//unliking
}
else{
post.likes.add(userId);//liking
}

//update the post document with new like list
await postsCollection.doc(postId).update({
  'likes':post.likes
});


}
else{
throw Exception("Post not found");
}

}
catch(e){
throw Exception("Error toggling like:$e");

}
}

@override
  Future<void> addComment(String postId, Comment comment)async {
    try{
//get post document
final postDoc= await postsCollection.doc(postId).get();

if(postDoc.exists){
final post=Post.fromJson(postDoc.data() as Map<String,dynamic>);

//add new comment to comments list
post.comments.add(comment);

//update post document with new comments list IN FIRESTORE
await postsCollection.doc(postId).update({
  'comments':post.comments.map((comment)=>comment.toJson()).toList()
});

}
else{
  throw Exception("Post not found");
}
    }
    catch(e){
      throw Exception("Error adding comment: $e");
    }
    
  }
   
  

  @override
  Future<void> deleteComment(String postId, String commentId) async{
  try{
//get post document
final postDoc= await postsCollection.doc(postId).get();

if(postDoc.exists){
final post=Post.fromJson(postDoc.data() as Map<String,dynamic>);

//delte  comment to comments list
post.comments.removeWhere((comment)=>comment.id==commentId);

//update post document with new comments list IN FIRESTORE
await postsCollection.doc(postId).update({
  'comments':post.comments.map((comment)=>comment.toJson()).toList()
});

}
else{
  throw Exception("Post not found");
}
  }
  
    catch(e){
      throw Exception("Error deleting comment: $e");
    }
       }
}

 