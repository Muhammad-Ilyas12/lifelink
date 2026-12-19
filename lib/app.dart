import 'package:flutter/material.dart';
import 'core/them/app_them.dart';
import 'core/constant/app_constant.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';

class LifeLinkApp extends StatelessWidget {
  const LifeLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}