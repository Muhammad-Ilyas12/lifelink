import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';

/// Social login icons under the login/signup forms.
/// Google works. Apple and Facebook show a "coming soon" message.
class SocialLoginRow extends StatelessWidget {
  final VoidCallback? onGoogleTap;
  final VoidCallback? onAppleTap;
  final VoidCallback? onFacebookTap;

  const SocialLoginRow({super.key, this.onGoogleTap, this.onAppleTap, this.onFacebookTap});

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This sign-in option is coming soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _icon(context, Icons.g_mobiledata_rounded, onGoogleTap ?? () => _soon(context)),
        SizedBox(width: context.w(AppConstants.paddingM)),
        _icon(context, Icons.apple, onAppleTap ?? () => _soon(context)),
        SizedBox(width: context.w(AppConstants.paddingM)),
        _icon(context, Icons.facebook, onFacebookTap ?? () => _soon(context)),
      ],
    );
  }

  Widget _icon(BuildContext context, IconData icon, VoidCallback onTap) {
    final size = context.w(52);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
        ),
        child: Icon(icon, size: context.w(24), color: AppColors.textPrimary),
      ),
    );
  }
}