import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_text_field.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/comment.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/post.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/components/comment_tile.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_states.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/pages/profile_page.dart';

class PostTile extends StatefulWidget {
  final void Function()? onDeletePressed;
  final Post post;

  const PostTile({super.key, required this.post, this.onDeletePressed});

  @override
  State<PostTile> createState() => _PostTileState();
}

class _PostTileState extends State<PostTile> {
  // cubits
  late final postCubit = context.read<PostCubit>();
  late final profileCubit = context.read<ProfileCubit>();

  bool isOwnPost = false;

  // current user
  AppUser? currentUser;

  // post user
  ProfileUser? postUser;

  @override
  void initState() {
    super.initState();
    getCurrentuser();
    fetchPostUser();
  }

  void getCurrentuser() {
    final authCubit = context.read<AuthCubit>();
    currentUser = authCubit.currentUser;
    isOwnPost = (widget.post.userId == currentUser!.uid);
  }

  Future<void> fetchPostUser() async {
    final fetchedUser = await profileCubit.getUserProfile(widget.post.userId);

    if (fetchedUser != null) {
      setState(() {
        postUser = fetchedUser;
      });
    }
  }

  /*


likes

 */

  // user tapped the like button
  void toggleLikePost() {
    //current like status
    final hasLiked = widget.post.likes.contains(currentUser!.uid);

    //optimistically like &update UI 2:22
    setState(() {
      //setting state locally b4 we update like in cubit

      if (hasLiked) {
        widget.post.likes.remove(currentUser!.uid); //unlike
      } else {
        widget.post.likes.add(currentUser!.uid); //like
      }
    });
    //update like
    postCubit.toggleLikePost(widget.post.postId, currentUser!.uid).catchError((error) {
      //if there's an error then revert back to original values
      setState(() {
        if (hasLiked) {
          widget.post.likes.remove(currentUser!.uid); //revert back to like
        } else {
          widget.post.likes.add(currentUser!.uid); //revert back to unlike
        }
      });
    });
  }

  /*
COMMENTS
 */

  final commentTextController = TextEditingController();
  //open a comment box->user types somewthing in

  void openNewCommentBox() {
    showDialog(
      context: context,
      builder: ((context) => AlertDialog(
        content: MyTextField(controller: commentTextController, hintText: "Type a comment", obscureText: false),

        actions: [
          //cancel button
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text("Cancel"),
          ),

          //save button
          TextButton(
            onPressed: () {
              addComment();
              Navigator.of(context).pop();
            },
            child: const Text("Save"),
          ),
        ],
      )),
    );
  }

  void addComment() {
    //create a new comment
    final newComment = Comment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      postId: widget.post.postId,
      userId: currentUser!.uid,
      userName: currentUser!.name,
      text: commentTextController.text,
      timestamp: DateTime.now(),
    );

    //add comment using cubit
    if (commentTextController.text.isNotEmpty) {
      postCubit.addComment(widget.post.postId, newComment);
    }
  }

  @override
  dispose() {
    commentTextController.dispose();
    super.dispose();
  }

  // show options when delete
  void showOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Post?"),
        actions: [
          // cancel button
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Cancel")),

          // delete button
          TextButton(
            onPressed: () {
              widget.onDeletePressed?.call();
              Navigator.of(context).pop();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // build ui
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.secondary,
      child: Column(
        children: [
          //top section:profile pic /name /deelte button
          GestureDetector(onTap:
          ()=>
          Navigator.push(
            context, MaterialPageRoute(builder: (context)=>
          ProfilePage(
            uid: widget.post.userId
          )
          )
          )
         ,   child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  //profile pic
                  postUser?.profileImageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: postUser!.profileImageUrl,
                          errorWidget: (context, url, error) => const Icon(Icons.person),
                          imageBuilder: (context, imageProvider) => Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
                            ),
                          ),
                        )
                      : const Icon(Icons.person),
                  const SizedBox(width: 10),
                  // name
                  Text(
                    widget.post.userName,
                    style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary, fontWeight: FontWeight.bold),
                  ),
            
                  const Spacer(),
                  // delete button
                  if (isOwnPost)
                    //    IconButton(onPressed: showOptions, icon: const Icon(Icons.delete)),take extra space so we use gesture detctor+icon whoich does the same thing
                    GestureDetector(
                      onTap: showOptions,
                      child: Icon(Icons.delete, color: Theme.of(context).colorScheme.primary),
                    ),
                ],
              ),
            ),
          ),

          // image
          CachedNetworkImage(
            imageUrl: widget.post.imageUrl,
            height: 430,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) => const SizedBox(height: 430),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),

          //buttons-> like , comment , timestamp
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                SizedBox(
                  width: 50,
                  child: Row(
                    children: [
                      //like button
                      GestureDetector(
                        onTap: toggleLikePost,
                        child: Icon(
                          widget.post.likes.contains(currentUser!.uid) ? Icons.favorite : Icons.favorite_border,
                          color: widget.post.likes.contains(currentUser!.uid)
                              ? Colors.red
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.post.likes.length.toString(),
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                //comment button
                GestureDetector(
                  onTap: openNewCommentBox,
                  child: Icon(Icons.comment, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(height: 5),

                Text(
                  widget.post.comments.length.toString(),
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12),
                ),
                const Spacer(),
                //timestamp
                Text(widget.post.timestamp.toString()),
              ],
            ),
          ),

          //caption
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20),
            child: Row(
              children: [
                Text(
                  widget.post.userName,
                  style: const TextStyle(/*color: Theme.of(context).colorScheme.primary*/ fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),

                //text
                Text(widget.post.text),
              ],
            ),
          ),

          //comment section
          BlocBuilder<PostCubit, PostsStates>(
            builder: ((context, state) {
              //loaded
              if (state is PostsLoaded) {
                //find the individual post in loaded posts
                final post = state.posts.firstWhere((post) => (post.postId == widget.post.postId));

                if (post.comments.isNotEmpty) {
                  //how many comments to show
                  int showCommentCount = post.comments.length;

                  //comment section
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: showCommentCount,
                    itemBuilder: (context, index) {
                      //get individual comment
                      final comment = post.comments[index];

                      //comment tile Ui
                      return CommentTile(comment: comment);
                    },
                  );
                }
              }

              //loading
              if (state is PostsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              //ERROR
              else if (state is PostsError) {
                return Center(child: Text(state.message));
              } else {
                return const SizedBox();
            }}
            ),
          ),
        ],
      ),
    );
  }
}
