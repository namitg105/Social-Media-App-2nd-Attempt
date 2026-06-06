/*
LOGIN PAGE 

on this page , an existing user can login with their email,pw

--------------------------------------------------------------------
 Once the user successfully ;logs in , they would be  redirected to Home Page

 IF user doesnt have an account , they can go to the register page from here to create one
 
 */

import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override

  //build ui
  Widget build(BuildContext context) {

    //SCAFFOLD
    return const  Scaffold(backgroundColor: Colors.blue,);
  }
}