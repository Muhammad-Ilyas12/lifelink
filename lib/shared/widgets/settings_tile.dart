import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';

/// Settings/Profile screen ki har row (icon + label + trailing) — Switch,
/// arrow, ya koi value dikhane ke liye reusable, taake har jaga Row/Padding
/// dobara likhna na pade.
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.h(12)),
        child: Row(
          children: [
            Icon(icon, size: context.w(25), color: iconColor ?? AppColors.textSecondary , fontWeight: FontWeight.bold,),
            SizedBox(width: context.w(AppConstants.paddingM)),
            Expanded(
              child: Text(label, style: AppTextStyles.bodyLarge.copyWith(fontSize: context.sp(14))),
            ),
            trailing ?? Icon(Icons.chevron_right, size: context.w(20), color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}