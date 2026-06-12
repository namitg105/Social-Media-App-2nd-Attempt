import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/home/presentation/components/my_drawer_tile.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/pages/profile_page.dart';
import 'package:social_media_app_2nd_attempt/features/search/presentation/pages/serach_page.dart';
import 'package:social_media_app_2nd_attempt/features/settings/pages/settings_page.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            children: [
              //logo
              Padding (
                padding: const EdgeInsets.symmetric(vertical: 50.0),
                child: Icon(
                  Icons.person,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              //divider line
              Divider(
                color: Theme.of(context).colorScheme.secondary,
              ),
              //home tile
              MyDrawerTile(title: "H O M E", icon: Icons.home,onTap:()=>Navigator.of(context).pop(),),
              //profile tile
              MyDrawerTile(title: "P R O F I L E", 
              icon: Icons.person,
              //pop menu drawer
              onTap: (){Navigator.of(context).pop();
              //get current user id 
              final user=context.read<AuthCubit>().currentUser;
              String? uid=user!.uid;

              //navigate to profile page 
              Navigator.push(context, MaterialPageRoute(builder: (context)=> ProfilePage(uid: uid,),)
              );
              },),
              //search tile
              MyDrawerTile(title: "S E A R C H", icon: Icons.search,onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (context)=>const SearchPage())),),
              //settings tile
              MyDrawerTile(title: "S E T T I N G S", icon: Icons.settings,onTap:  ()=>Navigator.push(context, MaterialPageRoute(builder: (context)=>const SettingsPage())),),
              
              const Spacer(),
              //logout tile
              MyDrawerTile(title: "L O G O U T", icon: Icons.logout,onTap:context.read<AuthCubit>().logout,// when I convert it to ()=>context.read<AuthCubit>().logout , button doesn't work but when I remove it the button works why ?
              ),
            ],
          ),
        ),
      ),
    );
  }
}
