import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_text_field.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/domain/entities/post.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_states.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';

class UploadPostPage extends StatefulWidget {
  const UploadPostPage({super.key});

  @override
  State<UploadPostPage> createState() => _UploadPostPageState();
}

class _UploadPostPageState extends State<UploadPostPage> {
  //mobile image pick
  PlatformFile? imagePickedFile;

  //web image pick
  Uint8List? webImage;

  //textcontroller->caption
  final captionController = TextEditingController();

  //anytime someone wants to add new post it would be from the current user
  AppUser? currentUser;

  @override
  void initState() {
    super.initState();

    getCurrentUser();
  }

  //get current user
  void getCurrentUser() {
    final authCubit = context.read<AuthCubit>();
    currentUser = authCubit.currentUser;
  }

  //select image(similar to edit profile page)
  //pick image

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: kIsWeb,
    ); // FilePicker.platform.pickFiles; in video becasue of file_picker: 10.3.8  which is older version //document this and post on twitter

    if (result != null) {
      setState(() {
        imagePickedFile = result.files.first;

        if (kIsWeb) {
          webImage = imagePickedFile!.bytes;
        }
      });
    }
  }

  //create and upload the post
  void uploadPost() {
    //check if both the image and caption are provided
    if (imagePickedFile == null || captionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Both image and caption are required")));
      return;
    }

    //create a newpost
    final newPost = Post(
      postId: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: currentUser!.uid,
      userName: currentUser!.name,
      text: captionController.text,
      imageUrl: '',
      timestamp: DateTime.now(),
      likes: [],//beginning it would have a blank list
    comments: []);

    //post cubit
    final postCubit = context.read<PostCubit>();

    //web upload
    if (kIsWeb) {
      postCubit.createPost(newPost, imageBytes: imagePickedFile?.bytes);
    }
    //mobile upload
    else {
      postCubit.createPost(newPost, imagePath: imagePickedFile?.path);
    }
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PostCubit, PostsStates>(
      builder: (context, state) {
        print(state);
        if (state is PostsLoading || state is PostsUploading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        //otherwise
        return buildUploadPage();
      },

      //go to prev page when upload is done and posts are loaded 
      listener: (context, state) {
        if(state is PostsLoaded){
          Navigator.pop(context);
        }
      },
    );
  }

  Widget buildUploadPage() {
    return ConstrainedScaffold(
      appBar: AppBar(
        actions: [
          IconButton(onPressed: uploadPost, icon:const Icon( Icons.upload))
        ],
        title: const Text("Create Post"),
        foregroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
      ),
      body: Center(
        child: Column(children: [
          //image preview for web
          if (kIsWeb && webImage != null)
            Image.memory(webImage!),
          //image preview for mobile
          if (!kIsWeb && imagePickedFile != null)
            Image.file(File(imagePickedFile!.path!)),


            //pick image button
MaterialButton(onPressed: pickImage,
color: Colors.blue,
child: const Text("Pick Image"),
)        ,

//caption text box
MyTextField(controller: captionController, hintText:"Caption", obscureText: false)
          
        ],),
      ),
    );
  }
}
