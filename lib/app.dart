import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/data/firebase_auth_repo.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_states.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/pages/auth_page.dart';
import 'package:social_media_app_2nd_attempt/features/home/presentation/pages/home_page.dart';
import 'package:social_media_app_2nd_attempt/features/post/data/firebase_post_repo.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/profile/data/firebase_profile_repo.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/search/data/firebase_search_repo.dart';
import 'package:social_media_app_2nd_attempt/features/search/presentation/cubits/search_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/storage/data/firebase_storage_repo.dart';
import 'package:social_media_app_2nd_attempt/themes/theme_cubit.dart';

/*

APP-> ROOT-LEVEL
---------------------------------------------------------------------------
INITIALISE  Repos for database
  -firebase
Bloc Providers - for state mangement purpose
   -auth
   -profile
   -post 
   -search
   -theme
   
Check AUth State
  -Unauthenticated->auth page(login/register)
  -Authenticated->home page
 */
class MyApp extends StatelessWidget {
  //auth repo
  final firebaseAuthRepo = FirebaseAuthRepo(); //see what happens if we use AuthRepo only not FirebaseAuthRepo
  //profile repo
  final firebaseProfileRepo = FirebaseProfileRepo(); //see what happens if we use AuthRepo only not FirebaseAuthRepo
  MyApp({super.key});
  // storage repo
  final firebaseStorageRepo=FirebaseStorageRepo();

  //post repo
  final firebasePostRepo=FirebasePostRepo();

  //search repo
    final firebaseSearchRepo=FirebaseSearchRepo();


  @override
  Widget build(BuildContext context) {
    //provide cubits to our app
    return MultiBlocProvider(
      providers: [
        //auth cubit
        BlocProvider<AuthCubit>(create: (context) => AuthCubit(authRepo: firebaseAuthRepo)..checkAuth()),

        //profile cubit
        BlocProvider<ProfileCubit>(create: (context) => ProfileCubit(profileRepo: firebaseProfileRepo,storageRepo: firebaseStorageRepo)),

        //post cubit
        BlocProvider<PostCubit>(create: (context) => PostCubit(postRepo: firebasePostRepo, storageRepo: firebaseStorageRepo)),
    
    
    //search cubit
        BlocProvider<SearchCubit>(create: (context) => SearchCubit(searchRepo: firebaseSearchRepo)),


//theme cubit
BlocProvider<ThemeCubit>(create: (context)=>ThemeCubit())
      ],
      //bloc builder: themes
      child: BlocBuilder<ThemeCubit,ThemeData>(builder: (context,currentTheme)=>
        MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: currentTheme,

        //bloc builder: check current auth state
        home: BlocConsumer<AuthCubit, AuthState>(
          builder: (context, authState) {
            print(authState);
            if (authState is Unauthenticated) {
              // -Unauthenticated->auth page(login/register)
              return const AuthPage();
            }
            if (authState is Authenticated) {
              //-Authenticated->home page
              return const HomePage();
            }
            //loading..
            else {
              //show loading indicator while checking auth state
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
          },

          //listen for any errors
          listener: (context, authState) {
            if (authState is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${authState.message}")));
            }
          },
        ),
      )
      )

     ); }
    
  }

