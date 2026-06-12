/*
FOLLOW BUTTON

THIS IS A FOLLOW/UNFOLLOW BUTTon
------------------------------------------------------------------------------------
TO USE THIS WIDGET, YOU NEED 
- A FUNCTION(EX. toggleFollow()),
isFollowing( eg false -> then we will show follow buttton instead of unfollow button)
*/

import 'package:flutter/material.dart';

class FollowButton extends StatelessWidget {

  final void Function()? onPressed;
  final bool isFollowing;
  const FollowButton({super.key,required this.onPressed, required this.isFollowing});

  @override
  Widget build(BuildContext context) {
    return  Padding(
      //outside padding
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: MaterialButton(
          onPressed: onPressed,

          //padding inside
          padding: const EdgeInsets.all( 25),
          color: isFollowing ? Theme.of(context).colorScheme.primary 
          :Colors.blue,
                    child: Text(
            isFollowing
             ? "UnFollow"
             :"Follow"
         ,
         style: TextStyle(
          color: Theme.of(context).colorScheme.secondary,
          fontWeight: FontWeight.bold
         ), 
         ),
        ),
      ),
    );
  }
}