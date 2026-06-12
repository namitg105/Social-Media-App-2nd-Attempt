import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/home/presentation/components/my_drawer.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/components/post_tile.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_states.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/pages/upload_post_page.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  //post cubit
  late final postCubit=context.read<PostCubit>();

  @override
  void initState(){
  
    super.initState();

    //fetch all posts
    fetchAllPosts();
 }
 void fetchAllPosts(){
  postCubit.fetchAllPosts();
 }

 void deletePost(String postId){
postCubit.deletePost(postId);
fetchAllPosts();
 }
  @override
  Widget build(BuildContext context) {
    //build ui 
    return  ConstrainedScaffold(
      appBar: AppBar(
        foregroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          //upload new post button 
          IconButton(onPressed: ()=>Navigator.push(context, MaterialPageRoute(builder: (context)=>UploadPostPage())), icon:const Icon(Icons.add))
        ],
        title: const Text("Home"),
        centerTitle: true,
      ),

      body: BlocBuilder<PostCubit,PostsStates>(builder: ((context, state) {
        //loading & uploading
        if(state is PostsLoading && state is PostsUploading){
          return const Center(child: CircularProgressIndicator());
        }

        //loaded
        else if(state is PostsLoaded){
          final allPosts=state.posts;

          //posts empty
          if(allPosts.isEmpty){
            return const Center(child: Text("No posts available!"));
          }
          return ListView.builder(
            itemCount: allPosts.length,
            itemBuilder: (context, index) {
              //get individual posts
              final post=allPosts[index];

              //image
              return PostTile(post: post,onDeletePressed:()=> deletePost(post.postId),);
            },
          );
        }

        //eroro
        else if(state is PostsError){
          return Center(child: Text(state.message));
        }
        else{
          return const SizedBox();
        }
      })),
      drawer:const  MyDrawer(),
    );
  }
}