import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app_2nd_attempt/features/profile/presentation/components/user_tile.dart';
import 'package:social_media_app_2nd_attempt/features/responsive/constrained_scaffold.dart';
import 'package:social_media_app_2nd_attempt/features/search/presentation/cubits/search_cubit.dart';
import 'package:social_media_app_2nd_attempt/features/search/presentation/cubits/search_states.dart';


class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final searchController = TextEditingController();
  late final SearchCubit searchCubit = context.read<SearchCubit>();

  @override
  void initState() {
    super.initState();
    // listen for each key struck and perform serach each time we type a character
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = searchController.text.trim();
    searchCubit.searchUsers(query);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedScaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
         decoration:  InputDecoration(
            hintText: "Search users...",
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
        ),
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          // Loaded   
          if (state is SearchLoaded) {
            final users = state.users;

//no users
            if (users.isEmpty) {
              return const Center(
                child: Text("No users found"),
              );
            }
//users 
            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return UserTile(user: user!);
              },
            );
          } 
          // Loading 
          else if (state is SearchLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } 
          // error
          else if (state is SearchError) {
            return Center(
              child: Text(state.message),
            );
          } 
          // default
          else {
            return const Center(
              child: Text("Start searching for users.."),
            );
          }
        },
      ),
    );
  }
}