class AppAssets {
  static const String avatarsPath = 'assets/images';

  static const List<String> avatars = [
    '$avatarsPath/avatar_3.png',
    '$avatarsPath/avatar_1.png',
    '$avatarsPath/avatar_2.png',
  ];

  static const int defaultAvatarIndex = 1;
  static String get defaultAvatar => avatars[defaultAvatarIndex];
  static const String available = 'assets/images/available.png';
  static const String watchNow = 'assets/images/watch_now.png';
  static const String logoImage = 'assets/images/logo.png';
}
