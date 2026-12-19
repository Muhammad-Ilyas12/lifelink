import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';

enum CustomButtonType { primary, outline, text }

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final CustomButtonType type;
  final bool isLoading;
  final IconData? icon;
  final double? width;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = CustomButtonType.primary,
    this.isLoading = false,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final buttonHeight = context.h(AppConstants.buttonHeight);

    final child = isLoading
        ? SizedBox(
      height: context.w(20), width: context.w(20),
      child: CircularProgressIndicator(
        strokeWidth: 2.2,
        color: type == CustomButtonType.primary ? AppColors.textOnPrimary : AppColors.primary,
      ),
    )
        : Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: context.w(18)),
          SizedBox(width: context.w(AppConstants.paddingS)),
        ],
        Text(label, style: TextStyle(fontSize: context.sp(16))),
      ],
    );

    final buttonWidth = width ?? double.infinity;

    switch (type) {
      case CustomButtonType.primary:
        return SizedBox(
          width: buttonWidth, height: buttonHeight,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.w(AppConstants.radiusLarge))),
            ),
            child: child,
          ),
        );
      case CustomButtonType.outline:
        return SizedBox(
          width: buttonWidth, height: buttonHeight,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.w(AppConstants.radiusLarge))),
            ),
            child: child,
          ),
        );
      case CustomButtonType.text:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          child: child,
        );
    }
  }
}