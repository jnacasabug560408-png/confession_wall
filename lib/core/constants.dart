/// App-wide constant values.
class AppConstants {
  AppConstants._();

  static const String appName = 'Unsaid Confession Wall';
  static const String tagline =
      'Share your thoughts. Express your feelings. Stay anonymous.';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String communitiesCollection = 'communities';
  static const String membershipsCollection = 'memberships';
  static const String submissionsCollection = 'submissions';
  static const String confessionsCollection = 'confessions';
  static const String reactionsCollection = 'reactions';
  static const String reportsCollection = 'reports';

  // Roles (global). Community admins are found through communities.ownerUid.
  static const String roleUser = 'user';
  static const String roleSystemAdmin = 'sysadmin';

  // The public wall is a special "destination" for posts.
  static const String publicWallId = 'public';
  static const String publicWallName = 'Public Wall';

  // Limits
  static const int minConfessionLength = 10;
  static const int maxConfessionLength = 1000;
  static const int minPasswordLength = 6;

  static const List<String> communityCategories = [
    'Academic Stress',
    'Relationships',
    'Family Matters',
    'Personal Growth',
    'Work and Career',
    'Friendship',
    'Mental Wellness',
    'Other',
  ];
}