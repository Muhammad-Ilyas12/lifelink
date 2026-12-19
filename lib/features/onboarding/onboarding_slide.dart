import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import 'onboarding_data.dart';

class OnboardingSlide extends StatelessWidget {
  final OnboardingItem item;

  const OnboardingSlide({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: context.w(AppConstants.paddingL)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: context.screenHeight * 0.4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: context.w(140),
              height: context.w(140),
              decoration: const BoxDecoration(
                color: AppColors.surfaceTint,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, size: context.w(56), color: AppColors.primary),
            ),
            SizedBox(height: context.h(AppConstants.paddingL)),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: AppTextStyles.heading1.copyWith(fontSize: context.sp(24)),
            ),
            SizedBox(height: context.h(AppConstants.paddingS)),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14)),
            ),
          ],
        ),
      ),
    );
  }
}