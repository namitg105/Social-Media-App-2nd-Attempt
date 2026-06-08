import 'package:flutter/material.dart';
import 'package:social_media_app_2nd_attempt/features/home/presentation/components/my_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    //build ui 
    return  Scaffold(
      appBar: AppBar(
        
        title: const Text("Home"),
        centerTitle: true,
      ),
      drawer:const  MyDrawer(),
    );
  }
}