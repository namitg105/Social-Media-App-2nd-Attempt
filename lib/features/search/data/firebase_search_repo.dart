import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_app_2nd_attempt/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app_2nd_attempt/features/search/domain/search_repo.dart';

class FirebaseSearchRepo implements SearchRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<ProfileUser>> searchUsers(String query) async {
    try {
      // Fetch matching profile documents starting with prefix string matching query rules
      final result = await _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return result.docs
          .map((doc) => ProfileUser.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception("Error searching users: $e");
    }
  }
}