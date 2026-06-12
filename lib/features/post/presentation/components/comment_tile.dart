import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/comment.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_cubit.dart';

class CommentTile extends StatefulWidget {
  final Comment comment;
  const CommentTile({super.key, required this.comment});

  @override
  State<CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<CommentTile> {

  //current user
  AppUser? currentUser;
  bool isOwnPost=false;

  @override
  void initState(){
    super.initState();

    getCurrentUser();
  }

  void getCurrentUser(){
    //get current user from auth cubit
    //we will need it to show delete button for own comments
    final authCubit=context.read<AuthCubit>();
    currentUser=authCubit.currentUser;
    //check if this comment belongs to current user
    isOwnPost=(widget.comment.userId==currentUser!.uid);
  }

   // show options when delete
  void showOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Comment?"),
        actions: [
          // cancel button
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Cancel")),

          // delete button
          TextButton(
            onPressed: () {
context.read<PostCubit>().deleteComment(widget.comment.postId,widget.comment.id);           
 Navigator.of(context).pop();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return  Padding(
                        padding:const   EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          children: [
                            //name
                            Text(widget.comment.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                           
                           const SizedBox(width: 10,),
                           
                            //comment text
                            Text(widget.comment.text),

                            const Spacer(),

//delete button
if(isOwnPost)
GestureDetector(
onTap: showOptions,
child:  Icon(Icons.more_horiz,
 color: Theme.of(context).colorScheme.primary),
)

                          ],
                        ),
                      );
  }
}