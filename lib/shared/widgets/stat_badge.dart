import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';

/// Home screen ke "Total Donors" / "Lives Saved" jaise chhote stat cards.
class StatBadge extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const StatBadge({super.key, required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: context.w(AppConstants.iconCircleSize),
              height: context.w(AppConstants.iconCircleSize),
              decoration: const BoxDecoration(color: AppColors.surfaceTint, shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.primary, size: context.w(20)),
            ),
            SizedBox(width: context.w(AppConstants.paddingS)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: AppTextStyles.heading3.copyWith(fontSize: context.sp(18)),
                      overflow: TextOverflow.ellipsis),
                  Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(11))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}