import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../auth/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // Give Firebase time to restore the saved session (if any).
    // .first waits for the first ACTUAL result of the stream, unlike
    // currentUser which can be null synchronously.
    final user = await ref.read(authServiceProvider).authStateChanges.first;

    await Future.delayed(AppConstants.splashDuration);
    if (!mounted) return;
    if (user == null) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    } else if (!user.emailVerified) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.verifyEmail);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.splashGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // White circle with a red logo inside
              Container(
                padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(Icons.bloodtype, color: AppColors.primary, size: context.w(56)),
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),
              Text(
                AppConstants.appName,
                style: TextStyle(color: Colors.white, fontSize: context.sp(32), fontWeight: FontWeight.bold),
              ),
              SizedBox(height: context.h(AppConstants.paddingS)),
              Text(
                AppConstants.appTagline,
                style: TextStyle(color: Colors.white70, fontSize: context.sp(14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}