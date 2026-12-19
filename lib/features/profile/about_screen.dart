import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('About Us', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
          child: Column(
            children: [
              Icon(Icons.bloodtype, color: AppColors.primary, size: context.w(56)),
              SizedBox(height: context.h(AppConstants.paddingS)),
              Text(AppConstants.appName, style: AppTextStyles.heading1.copyWith(fontSize: context.sp(24))),
              Text(AppConstants.appTagline, style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
              SizedBox(height: context.h(AppConstants.paddingL)),
              Text(
                'LifeLink is a platform that connects blood donors with patients in need. '
                    'Our mission is to save lives through the power of community.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14)),
              ),
              SizedBox(height: context.h(AppConstants.paddingXL)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _badge(context, Icons.shield_outlined, 'Safe'),
                  _badge(context, Icons.verified_outlined, 'Verified'),
                  _badge(context, Icons.favorite_outline, 'Free Service'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(BuildContext context, IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: context.w(24)),
        SizedBox(height: context.h(4)),
        Text(label, style: TextStyle(fontSize: context.sp(12), color: AppColors.textSecondary)),
      ],
    );
  }
}