import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/data/firebase_auth_repo.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_states.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/pages/auth_page.dart';
import 'package:social_media_app_2nd_attempt/features/home/presentation/pages/home_page.dart';
import 'package:social_media_app_2nd_attempt/features/profile/data/firebase_profile_repo.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/storage/data/firebase_storage_repo.dart';
import 'package:social_media_app_2nd_attempt/themes/light_mode.dart';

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

  @override
  Widget build(BuildContext context) {
    //provide cubits to our app
    return MultiBlocProvider(
      providers: [
        //auth cubit
        BlocProvider<AuthCubit>(create: (context) => AuthCubit(authRepo: firebaseAuthRepo)..checkAuth()),

        //profile cubit
        BlocProvider<ProfileCubit>(create: (context) => ProfileCubit(profileRepo: firebaseProfileRepo,storageRepo: firebaseStorageRepo)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: lightMode,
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
      ),
    );
  }
}
