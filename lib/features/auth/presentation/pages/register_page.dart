import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_button.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/components/my_text_field.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';

class RegisterPage extends StatefulWidget {
    final void Function()? togglePages;

  const RegisterPage({super.key, required this.togglePages});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
 //text controllers

    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final pwController = TextEditingController();
    final confirmPwController = TextEditingController();
//register button pressed
void register(){
//prepare info 
final email = emailController.text;
final name = nameController.text;
final pw = pwController.text;
final confirmPw = confirmPwController.text;

//auth cubit
final authCubit=context.read<AuthCubit>();

//ensure fields aren't empty 
if(email.isNotEmpty&&pw.isNotEmpty&&confirmPw.isNotEmpty&&name.isNotEmpty){
  //ensure passwords match
  if(pw==confirmPw){
    //register user
    authCubit.register( name,  email,  pw);
  }
  //passwords don't match-> display error
  else{
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:  Text("Passwords don't match")));
  }
}

//fields are empty-> display error
else{
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:  Text("Please complete all fields")));
}


}

@override
  void dispose() {
pwController.dispose();
confirmPwController.dispose();
nameController.dispose();
emailController.dispose();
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

                //create account  message
                Text(
                  "Let's create an account for you",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                //name textfield
                MyTextField(
                  controller: nameController,
                  obscureText: false,
                  hintText: "Name",
                ),
                const SizedBox(height: 10),
                //email  textfield
                MyTextField(
                  controller: emailController,
                  obscureText: false,
                  hintText: "Email",
                ),
                const SizedBox(height: 10),

                //pw textfield
                MyTextField(
                  controller: pwController,
                  obscureText: true,
                  hintText: "Password",
                ),
                const SizedBox(height: 10),

                //confirm pw textfield
                MyTextField(
                  controller: confirmPwController,
                  obscureText: true,
                  hintText: "Confirm password",
                ),

                const SizedBox(height: 25),

                //register button
                MyButton(
                  onTap: register, 
                text: "Register"
                ),
                const SizedBox(height: 50),
                //already a member , login now
                Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already a member?",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    GestureDetector(
                  onTap: widget.togglePages,
                  child: Text(
                    " Login now",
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
