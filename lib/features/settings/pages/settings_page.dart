/*
 SETTINGS PAGE

 -DARK MODE
 -BLOCKED USERS
 -ACCOUNT SETTINGS

 */
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';
import 'package:social_media_app_2nd_attempt/themes/theme_cubit.dart';


class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    //THEME CUUBIT
    final themeCubit = context.watch<ThemeCubit>();

//IS DARK MODE
bool isDarkMode=themeCubit.isDarkMode;
    return ConstrainedScaffold(
      appBar: AppBar(
        title: const Text("S E T T I N G S"),
        centerTitle: true,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Column(
        children: [
    //      const SizedBox(height: 10),
          
          ListTile(
            title: Text(
              "Dark Mode",
              style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: CupertinoSwitch(
              value: isDarkMode,
              onChanged: (value) => themeCubit.toggleTheme(),
            ),
          ),
        ],
      ),
    );
  }
}