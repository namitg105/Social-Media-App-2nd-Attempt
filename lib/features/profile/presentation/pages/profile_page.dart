import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/components/post_tile.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_states.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/components/bio_box.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/components/follow_button.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/components/profile_stats.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_states.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/pages/follower_page.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';

class ProfilePage extends StatefulWidget {
  final String uid; //to make this profile page not only for current user,
  // but also when you want to visit other people's profile
  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  //cubits
  late final authCubit = context.read<AuthCubit>();
  late final profileCubit = context.read<ProfileCubit>();
  //why without late its showing an error ?
  /*REASON->Flutter creates the _ProfilePageState object before it attaches that object to the widget tree.

During object creation, Dart tries to execute:

context.read<AuthCubit>()

But at that moment, the State object's context isn't ready yet.

Think of it like this:

1. Create _ProfilePageState object
2. Initialize its variables
3. Attach it to the widget tree
4. Call initState()
5. Call build()

Your code is trying to use context in step 2, but context only becomes valid after the state is attached to the tree in step 3.

That's why Flutter gives an error. */

  //current user
  late AppUser? currentUser = authCubit.currentUser;
  /*why late here?
  Good question. Let's look at this line:

late AppUser? currentUser = authCubit.currentUser;
Why late here?

Actually, you don't need late here.

Because you're already initializing the variable immediately:

AppUser? currentUser = authCubit.currentUser;

works perfectly.

late is only needed when you declare first and initialize later:

late AppUser? currentUser;

@override
void initState() {
  currentUser = authCubit.currentUser;
}

In your code, initialization happens on the same line, so late is unnecessary.

Why isn't VS Code showing "unused variable"?

Because Dart's analyzer doesn't always warn about unused instance fields.

You declared:

AppUser? currentUser = authCubit.currentUser;

but later you use:

title: Text(user.email),

where user comes from:

final user = state.profileUser;

So currentUser is indeed not used.

Many projects don't enable the lint rule for unused fields, so VS Code may not show a warning.

Can you remove it?

Yes.

Since you're getting the profile from:

if (state is ProfileLoaded) {
  final user = state.profileUser;
}

you don't need:

late AppUser? currentUser = authCubit.currentUser;

at all.

You can delete it:

// Remove this
late AppUser? currentUser = authCubit.currentUser;

and your page will work exactly the same.

Also, notice that now you're not using authCubit anywhere either:

late final authCubit = context.read<AuthCubit>();

If that's the complete file, you can remove that too.

So your state class could simply start with:

class _ProfilePageState extends State<ProfilePage> {
  late final profileCubit = context.read<ProfileCubit>();

  @override
  void initState() {
    super.initState();
    profileCubit.fetchUserProfile(widget.uid);
  }
}

Much cleaner.*/

  //posts count
  int postCount = 0;

  // on startup
  @override
  void initState() {
    super.initState();

    //load user profile
    profileCubit.fetchUserProfile(widget.uid); // for emiting the states
  }

  /*
FOLLOW/UNFOLLOW

 */
  void followButtonPressed() {
    final profileState = profileCubit.state;
    if (profileState is! ProfileLoaded) {
      return; //returm if profile is not loaded and wait for it to load
    }

    final profileUser = profileState.profileUser;
    final isFollowing = profileUser.followers.contains(currentUser!.uid);

    //optimistically updAte UI
    setState(() {
      //locally 2:57
      //unfollow
      if (isFollowing) {
        profileUser.followers.remove(currentUser!.uid);
      }
      //follow
      else {
        profileUser.followers.add(currentUser!.uid);
      }
    });

    //perform actual toggle in cubit
    profileCubit.toggleFollow(currentUser!.uid, widget.uid).catchError((error) {
      //revert the changes
      setState(() {
        //unfollow
        if (isFollowing) {
          profileUser.followers.add(currentUser!.uid);
        }
        //follow
        else {
          profileUser.followers.remove(currentUser!.uid);
        }
      });

      // //show error message
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text("Error toggling follow: $error"))
      // );
    });
  }

  @override
  Widget build(BuildContext context) {
    //is own post
    bool isOwnPost = (widget.uid == currentUser!.uid);

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        //loaded
        if (state is ProfileLoaded) {
          //get loaded user
          final user = state.profileUser;

          return ConstrainedScaffold(
            appBar: AppBar(
              actions: [
                //edit profile button
                if (isOwnPost)
                  IconButton(
                    onPressed: () =>
                        Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfilePage(user: user))),
                    icon: const Icon(Icons.settings),
                  ),
              ],
              foregroundColor: Theme.of(context).colorScheme.primary,
              title: Text(user.name),
              centerTitle: true,
            ),

            //body: Center(//check why removing padding and center  has no effect
            //body: Padding(
            body: ListView(
              children: [
                //email
                Center(
                  child: Text(user.email, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                ),
                const SizedBox(height: 25),

                //profile pic
                /*   Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  height: 120,
                  width: 120,
                  child: Center(
                    child: Icon(
                      Icons.person,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ), //beacuse of wrapping Icon with center we have whole horizonatl line as Container(without using height adn width), try removing it and see the effects
                  ),
                ),*/

                /*CachedNetworkImage is useful for loading the image and also caching it (cahcing means saving it on the local storage, so we dont have to refetch it every single time ) */
                CachedNetworkImage(
                  imageUrl: user.profileImageUrl,
                  //loading...
                  placeholder: (context, url) => const CircularProgressIndicator(),

                  //error->failed to load
                  errorWidget: (context, url, error) =>
                      Icon(Icons.person, size: 72, color: Theme.of(context).colorScheme.primary),

                  /*when its loaded */
                  imageBuilder: ((context, imageProvider) => Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: imageProvider, //before this was as a child:]
                        fit: BoxFit.cover,
                      ),
                    ),
                  )),
                ),
                const SizedBox(height: 25),

                //profile stats
                ProfileStats(
                  postCount: postCount,
                  followerCount: user.followers.length,
                  followingCount: user.following.length,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FollowerPage(
                        followers: user.followers,
                       following: user.following),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                //follow button
                if (!isOwnPost)
                  FollowButton(onPressed: followButtonPressed, isFollowing: user.followers.contains(currentUser!.uid)),

                //bio box
                Padding(
                  padding: const EdgeInsets.only(left: 25),
                  child: Row(
                    children: [
                      /*why only Bio goes to the left most and not other wigdets ?
                          
                          Because->This is a common Flutter layout question.
                          
                          A Row behaves differently because its default alignment is:
                          
                          mainAxisAlignment: MainAxisAlignment.start
                          
                          which means:
                          
                          Put children starting from the left side.
                          
                          Example:
                          
                          Row(
                              children: [
                                Text("Hello"),
                              ],
                          )
                          
                          The text appears at the left.
                          
                          But widgets like Container, Text, Icon, etc. don't position themselves. They simply take the position given by their parent.
                          
                          For example:
                          
                          Center(
                              child: Text("Hello"),
                          )
                          
                          The Center widget tells the Text to be centered.
                          
                          Why does Row seem special?
                          
                          Because Row is a layout widget.
                          
                          It controls where its children go:
                          
                          Row(
                              children: [
                                Icon(Icons.person),
                                Text("Namit"),
                              ],
                          )
                          
                          Result:
                          
                          | Icon  Namit                     |
                          
                          Left aligned by default.
                          
                          Column is similar
                          Column(
                              children: [
                                Text("A"),
                                Text("B"),
                              ],
                          )
                          
                          starts from the top because:
                          
                          mainAxisAlignment: MainAxisAlignment.start
                          
                          means top for a Column.
                          
                          To center a Row
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Hello"),
                              ],
                          )
                          
                          Now it moves to the center.
                          
                          If you show me the exact widget tree that's confusing you (the Row, Container, Column, etc.), I can explain precisely why that specific widget is going left while the others aren't. */
                      Text("Bio", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                BioBox(text: user.bio),
                //posts
                Padding(
                  padding: const EdgeInsets.only(left: 25, top: 25),
                  child: Row(
                    children: [Text("Posts", style: TextStyle(color: Theme.of(context).colorScheme.primary))],
                  ),
                ),
                const SizedBox(height: 10),

                //list of posts from this user
                BlocBuilder<PostCubit, PostsStates>(
                  builder: (context, state) {
                    // posts loaded..
                    if (state is PostsLoaded) {
                      // filter posts by user id
                      final userPosts = state.posts.where((post) => post.userId == widget.uid).toList();

                      postCount = userPosts.length;

                      return ListView.builder(
                        shrinkWrap: true, //static list 2:45
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: postCount,
                        itemBuilder: (context, index) {
                          // get individual post
                          final post = userPosts[index];

                          // return as post tile UI
                          return PostTile(
                            post: post,
                            onDeletePressed: () => context.read<PostCubit>().deletePost(post.postId),
                          );
                        },
                      );
                    }

                    // posts loading..
                    if (state is PostsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else {
                      return const Center(child: Text("No Posts found"));
                    }
                  },
                ),
              ],
            ),
          );
        }
        //loading..
        else if (state is ProfileLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        } else {
          return const Center(child: Text("No Profile found"));
        }
      },
    );
  }
}
