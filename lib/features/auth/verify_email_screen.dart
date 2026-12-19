import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifelink/services/firebase_auth_service.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/custome_button.dart';
import 'auth_provider.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  /// true when we arrive straight from sign up (send the first email automatically)
  final bool sendOnOpen;
  const VerifyEmailScreen({super.key, this.sendOnOpen = false});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  int _cooldown = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    if (widget.sendOnOpen) _sendEmail();
    // Check every 4 seconds whether the user has clicked the link
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) => _checkVerified());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkVerified({bool showMessage = false}) async {
    final verified = await ref.read(authServiceProvider).reloadAndCheckVerified();
    if (!mounted) return;
    if (verified) {
      _pollTimer?.cancel();
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);
    } else if (showMessage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email not verified yet. Please click the link in your inbox.')),
      );
    }
  }

  Future<void> _sendEmail() async {
    if (_sending || _cooldown > 0) return;
    setState(() => _sending = true);
    try {
      await ref.read(authServiceProvider).sendEmailVerification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email sent. Check your inbox and spam folder.')),
      );
      _startCooldown();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send the email. Please try again in a minute.')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startCooldown() {
    setState(() => _cooldown = 60);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_cooldown <= 1) {
        t.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _logout() async {
    await ref.read(authServiceProvider).signOut();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(authStateProvider).value?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mark_email_unread_outlined,
                  size: context.w(80), color: AppColors.primary),
              SizedBox(height: context.h(AppConstants.paddingL)),
              Text('Verify your email',
                  style: AppTextStyles.heading1.copyWith(fontSize: context.sp(24))),
              SizedBox(height: context.h(8)),
              Text(
                'We sent a verification link to\n$email\nClick the link, then come back here.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14)),
              ),
              SizedBox(height: context.h(AppConstants.paddingXL)),
              CustomButton(
                label: 'I have verified my email',
                onPressed: () => _checkVerified(showMessage: true),
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),
              CustomButton(
                label: _cooldown > 0 ? 'Resend email in ${_cooldown}s' : 'Resend verification email',
                type: CustomButtonType.outline,
                isLoading: _sending,
                onPressed: (_cooldown > 0 || _sending) ? null : _sendEmail,
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),
              CustomButton(
                label: 'Use a different account (Logout)',
                type: CustomButtonType.text,
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}