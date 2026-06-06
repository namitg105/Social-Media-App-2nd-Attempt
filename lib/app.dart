import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/data/firebase_auth_repo.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_states.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/pages/auth_page.dart';
import 'package:social_media_app_2nd_attempt/features/post/presentation/pages/home_page.dart';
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
  final authRepo =
      FirebaseAuthRepo(); //see what happens if we use AuthRepo only not FirebaseAuthRepo
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //provide cubit to our app
    return BlocProvider(
      create: (context) => AuthCubit(authRepo: authRepo)..checkAuth(),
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
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
          },

          //listen for any errors 
          listener: (context, authState) {
            if(authState is AuthError){
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error: ${authState.message}")),
              );
            }
          },
        ),
      ),
    );
  }
}
