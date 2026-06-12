/*
PROFILE STATS

This will be displyed on all profile pages
--------------------------------------------
Number of -
-posts
-followers
-following

 */

import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {
final int postCount;
final void Function()? onTap;
final int followerCount;

  final int followingCount;
  const ProfileStats({super.key, required this.postCount, required this.followerCount, required this.followingCount,required this.onTap});

  @override
  Widget build(BuildContext context) {

   //text style for count
   var textSTyleCount=TextStyle(
    fontSize: 20,
    color: Theme.of(context).colorScheme.inversePrimary
   );

//text Style for text
  var textStyleForText=TextStyle(
    color: Theme.of(context).colorScheme.primary
   );

    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          //posts
      SizedBox(
        width: 100,
        child: Column(
      children: [
        Text(postCount.toString(),style: textSTyleCount,),
        Text("Posts",style: textStyleForText,)
      ],
        ),
      )
      
        ,  //followers
      SizedBox(
        width: 100,
        child: Column(
      children: [
        Text(followerCount.toString(),style: textSTyleCount),
        Text("Followers",style: textStyleForText,)
      ],
        ),
      ),
      
          //following
        SizedBox(
      width: 100,
      child: Column(
        children: [
          Text(followingCount.toString(),style: textSTyleCount),
          Text("Follwing",style: textStyleForText,)
        ],
      ),
        )    ],
      ),
    );
  }
}