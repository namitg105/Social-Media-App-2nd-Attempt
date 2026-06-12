import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/comment.dart';

class Post {
  final String postId;
  final String userId;
  final String userName;
  final String text;
  final String imageUrl;
  final DateTime timestamp;
 final  List<String> likes;//store uids of people who like the post
 final List<Comment> comments;
  Post({required this.postId, required this.userId, required this.userName, required this.text, required this.imageUrl, required this.timestamp, required this.likes, required this.comments});

Post copyWith({String? imageUrl}){
  return Post(
  postId: postId,
  userId: userId, 
  userName: userName,
  text: text, 
  imageUrl: imageUrl ?? this.imageUrl, 
  likes: likes,
  timestamp: timestamp, 
  comments:comments);

}

//convert post->json
  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'userId': userId,
      'userName': userName,
      'text': text,
      'imageUrl': imageUrl,
      'timestamp': Timestamp.fromDate(timestamp),
      'likes':likes,
'comments':comments.map((comment)=>comment.toJson()).toList(),
    };
  }

  //convert json-> post
  factory Post.fromJson(Map<String, dynamic> json) {
 // prepare comments
  final List<Comment> comments =
      (json['comments'] as List<dynamic>?)
              ?.map((commentJson) => Comment.fromJson(commentJson))
              .toList() ??
          [];    
    return Post(
      postId: json['postId'],
      userId: json['userId'],
      userName: json['userName'],
      text: json['text'],
      imageUrl: json['imageUrl'],
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      likes:List<String>.from( json['likes'] ?? []),
      comments:comments
      
    );
  }
}