/// Sab route names yahan define hain — kahin bhi hardcoded string
/// '/login' jaisa nahi likhna, hamesha AppRoutes.login use karna.
/// Typo hone par compile-time error milega, runtime crash nahi.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String donorDetails = '/donors/details';
  static const String liveTracking = '/donors/tracking';
  static const String requestBlood = '/requests/new';
  static const String chatDetail = '/chats/detail';
  static const String myRequests = '/requests';
  static const String donorHistory = '/profile/history';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String language = '/settings/language';
  static const String aboutUs = '/settings/about';
  static const String findDonors = '/donors/find';
  // app_routes.dart mein add karo:
  static const String myInformation = '/profile/my-information';
  // app_routes.dart mein add karo:
  static const String newChat = '/chats/new';
  static const String verifyEmail = '/auth/verify-email';

}