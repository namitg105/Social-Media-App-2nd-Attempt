/*
LOGIN PAGE 

on this page , an existing user can login with their email,pw

--------------------------------------------------------------------
 Once the user successfully ;logs in , they would be  redirected to Home Page

 IF user doesnt have an account , they can go to the register page from here to create one
 
 */

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_button.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_text_field.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';

class LoginPage extends StatefulWidget {
  final void Function()? togglePages;
  const LoginPage({super.key, required this.togglePages});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //text controllers

  final emailController = TextEditingController();
  final pwController = TextEditingController();

  //login button pressed
  void login() {
    //prepare email and pw
    final String email = emailController.text;
    final String pw = pwController.text;

    //authcubit
    final authCubit = context.read<AuthCubit>();

    //ensure that the email and pw fields are not empty
    if (email.isNotEmpty && pw.isNotEmpty) {
      //login
      authCubit.login(email, pw);
    }
    //display error if some fields are empty
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both email and password")),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    pwController.dispose();
    super.dispose();
  }

  @override
  //build ui
  Widget build(BuildContext context) {
    //SCAFFOLD
    return ConstrainedScaffold(
      //body
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //logo
                Icon(
                  Icons.lock_open_rounded,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 50),

                //welcome back message
                Text(
                  "Welcome back, you've been missed!",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                //email textfield
                MyTextField(
                  controller: emailController,
                  obscureText: false,
                  hintText: "email",
                ),
                const SizedBox(height: 10),

                //pw textfield
                MyTextField(
                  controller: pwController,
                  obscureText: true,
                  hintText: "password",
                ),

                const SizedBox(height: 25),

                //login button
                MyButton(onTap: login, text: "Login"),
                const SizedBox(height: 50),
                //not a member , register now
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Not a member?",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.togglePages,
                      child: Text(
                        " Register now",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.inversePrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
