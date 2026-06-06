/*
Auth Page- This page determines whether to show login page or register page 
 */
import 'package:flutter/widgets.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/pages/login_page.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/pages/register_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
//initially show login page 
bool showLoginPage=true;


//toggle between pages 
void togglePages(){
setState(() {
  showLoginPage=!showLoginPage;
});  
}

  @override
  Widget build(BuildContext context) {
    if(showLoginPage){
      return   LoginPage(togglePages:togglePages,);

    }else{
      return   RegisterPage(togglePages: togglePages,);
    }

  }
}