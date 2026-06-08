import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app_2nd_attempt/app.dart';
import 'package:social_media_app_2nd_attempt/config/firebase_options.dart';

void main() async  {
  //firebase setup
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  //run app 
  runApp( MyApp());
}

