import 'package:flutter/material.dart';
import 'package:lifelink/features/donors/nearby_donors_screen.dart';
import 'app_routes.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/navigation/main_navigation.dart';
import '../../features/donors/donor_details_screen.dart';
import '../../features/donors/live_tracking_screen.dart';
import '../../features/donors/donor_model.dart';
import '../../features/requests/request_blood_screen.dart';
import '../../features/chats/chat_detail_screen.dart';
import '../../features/chats/chat_model.dart';
import '../../features/requests/my_requests_screen.dart';
import '../../features/profile/donor_history_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/profile/language_screen.dart';
import '../../features/profile/about_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/profile/my_information_screen.dart';
import '../../features/chats/new_chat_screen.dart';
import '../../features/auth/verify_email_screen.dart';

/// MaterialApp mein: onGenerateRoute: AppRouter.onGenerateRoute
/// Har naya screen banega to bas yahan ek 'case' add karna hoga —
/// baki files mein Navigator.pushNamed(context, AppRoutes.xxx) hi likhna hai.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buildRoute(const SplashScreen(), settings);

      case AppRoutes.onboarding:
        return _buildRoute(const OnboardingScreen(), settings);

      // TODO: login_screen.dart ban ne ke baad ye placeholder replace karo
      case AppRoutes.login:
        return _buildRoute(const LoginScreen(), settings);
      case AppRoutes.home:
        return _buildRoute(const MainNavigation(), settings);
      case AppRoutes.donorDetails:
        final donor = settings.arguments as DonorModel;
        return _buildRoute(DonorDetailsScreen(donor: donor), settings);

      case AppRoutes.liveTracking:
        final donor = settings.arguments as DonorModel;
        return _buildRoute(LiveTrackingScreen(donor: donor), settings);
      case AppRoutes.requestBlood:
        final raw = settings.arguments;
        final args = raw == null
            ? <String, dynamic>{}
            : Map<String, dynamic>.from(raw as Map);
        return MaterialPageRoute(
          builder: (_) => RequestBloodScreen(
            toUid: args['uid']?.toString(),
            toName: args['name']?.toString(),
          ),
        );

      case AppRoutes.newChat:
        return _buildRoute(const NewChatScreen(), settings);

      case AppRoutes.chatDetail:
        final args = Map<String, dynamic>.from(settings.arguments as Map);
        return MaterialPageRoute(
          builder: (_) => ChatDetailScreen(
            chatId: args['chatId'].toString(),
            otherName: args['otherName'].toString(),
          ),
        );
      case AppRoutes.myRequests:
        return _buildRoute(const MyRequestsScreen(), settings);
      case AppRoutes.donorHistory:
        return _buildRoute(const DonorHistoryScreen(), settings);
      case AppRoutes.notifications:
        return _buildRoute(const NotificationsScreen(), settings);
      case AppRoutes.settings:
        return _buildRoute(const SettingsScreen(), settings);
      case AppRoutes.language:
        return _buildRoute(const LanguageScreen(), settings);
      case AppRoutes.aboutUs:
        return _buildRoute(const AboutScreen(), settings);

      case AppRoutes.signup:
        return _buildRoute(const SignupScreen(), settings);
      case AppRoutes.findDonors:
        return _buildRoute(const NearbyDonorsScreen(), settings);

      case AppRoutes.myInformation:
        return _buildRoute(const MyInformationScreen(), settings);

      case AppRoutes.verifyEmail:
        final raw = settings.arguments;
        final args = raw == null
            ? <String, dynamic>{}
            : Map<String, dynamic>.from(raw as Map);
        return _buildRoute(
          VerifyEmailScreen(sendOnOpen: args['sendOnOpen'] == true),
          settings,
        );

      default:
        return _buildRoute(
          Scaffold(
            body: Center(child: Text('Route not found: ${settings.name}')),
          ),
          settings,
        );
    }
  }

  static Route<dynamic> _buildRoute(Widget screen, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => screen, settings: settings);
  }
}