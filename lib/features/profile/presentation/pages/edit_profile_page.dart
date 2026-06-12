import 'dart:io';
import 'dart:typed_data' show Uint8List;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_text_field.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_states.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileUser user;
  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // mobile image pick
  PlatformFile? imagePickedFile;

  //web pick image
  Uint8List? webImage;

  //pick image method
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

  //biotext controller
  final bioTextController = TextEditingController();
  //update profile button pressed
  void updateProfile() async {
    //profile cubit
    final profileCubit = context.read<ProfileCubit>();

    //prepare images & data
    final String uid = widget.user.uid;
    final imageMobilePath = kIsWeb ? null : imagePickedFile?.path;
    final imageWebBytes = kIsWeb ? imagePickedFile?.bytes : null;
    final String? newBio = bioTextController.text.isNotEmpty ? bioTextController.text : null;

    //only update profiel if there is somwthng to update
    if (imagePickedFile != null || newBio != null) {
      profileCubit.updateProfile(
        uid: uid,
        newBio: newBio,
        imageMobilePath: imageMobilePath,
        imageWebBytes: imageWebBytes,
      );
    }
    // nothing to update -> go to pevious page
    else {
      Navigator.pop(context);
    }
  }

  @override
  //build ui
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      builder: (context, state) {
        //profile loading
        if (state is ProfileLoading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [CircularProgressIndicator(), Text("Uploading")],
              ),
            ),
          );
        } else {
          //if loaded build ui(edit form)
          //profile error(not executed to keep it simple)

          return buildEditPage();
        }
      },
      listener: (context, state) {
        if (state is ProfileLoaded) {
          //pop the page
          Navigator.pop(context);
        }
      },
    );
  }

  Widget buildEditPage() {
    return ConstrainedScaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Edit Profile"),
        foregroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          //save button
          IconButton(onPressed: updateProfile, icon: const Icon(Icons.upload)),
        ],
      ),
      body: Column(
        children: [
          //profile picture
          Center(
            child: Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondary, shape: BoxShape.circle
              ),
              clipBehavior: Clip.hardEdge,// to fit inside circle 
              child:
                  //display selected image for mobile
                  (!kIsWeb && imagePickedFile != null)
                  ?
                    //return image file
                    Image.file(File(imagePickedFile!.path!),
                    fit: BoxFit.cover,)
                  //display selected image for web
                  : (kIsWeb && webImage != null)
                  ? Image.memory(webImage!)
                  :
                    //no image selected-> display existing profile pic (use cachedNetworkImage)
                    /*CachedNetworkImage is useful for loading the image and also caching it (cahcing means saving it on the local storage, so we dont have to refetch it every single time ) */
                    CachedNetworkImage(
                      imageUrl: widget.user.profileImageUrl,
                      //loading...
                      placeholder: (context, url) => const CircularProgressIndicator(),

                      //error->failed to load
                      errorWidget: (context, url, error) =>
                          Icon(Icons.person, size: 72, color: Theme.of(context).colorScheme.primary),
                      /*when its loaded */ imageBuilder: ((context, imageProvider) => Image(image: imageProvider,
                      fit: BoxFit.cover,/*not working */)),
                    ),
            ),
          ),

          const SizedBox(height: 25),

          //pick Image button
          Center(
            child: MaterialButton(onPressed: pickImage, color: Colors.blue, child: const Text("Pick Image")),
          ),

          //bio
          const Text("Bio"),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: MyTextField(controller: bioTextController, hintText: widget.user.bio, obscureText: false),
          ),
        ],
      ),
    );
  }
}
