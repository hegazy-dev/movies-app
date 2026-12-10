import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:movies/core/constants/app_assets.dart';

class UserProfile {
  final String name;
  final String phone;
  final int avatarIndex;

  const UserProfile({
    required this.name,
    this.phone = '',
    this.avatarIndex = AppAssets.defaultAvatarIndex,
  });
}

class ProfileRepository {
  DocumentReference<Map<String, dynamic>> _profile(String userId) {
    return FirebaseFirestore.instance.collection('users').doc(userId);
  }

  Future<UserProfile> getProfile(User user) async {
    final data = (await _profile(user.uid).get()).data();
    final avatarIndex = data?['avatarIndex'];
    return UserProfile(
      name: data?['name'] as String? ?? user.displayName ?? '',
      phone: data?['phone'] as String? ?? '',
      avatarIndex:
          avatarIndex is int &&
              avatarIndex >= 0 &&
              avatarIndex < AppAssets.avatars.length
          ? avatarIndex
          : AppAssets.defaultAvatarIndex,
    );
  }

  Future<void> saveProfile(String userId, UserProfile profile) {
    return _profile(userId).set({
      'name': profile.name,
      'phone': profile.phone,
      'avatarIndex': profile.avatarIndex,
    }, SetOptions(merge: true));
  }
}
