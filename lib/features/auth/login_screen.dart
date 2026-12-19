import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/custome_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import 'auth_provider.dart';
import 'social_login_row.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).login(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (success && mounted) {
      final user = ref.read(authServiceProvider).currentUser;
      final route = (user != null && !user.emailVerified)
          ? AppRoutes.verifyEmail
          : AppRoutes.home;
      Navigator.of(context).pushNamedAndRemoveUntil(route, (r) => false);
    }
  }

  /// Opens the Google account list and signs in. Google accounts are already verified.
  Future<void> _googleSignIn() async {
    if (_googleLoading) return;
    setState(() => _googleLoading = true);
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'cancelled' || e.code == 'popup-closed-by-user') return;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google sign-in failed: ${e.message ?? e.code}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google sign-in failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (err, _) => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_friendlyAuthError(err)))),
      );
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(AppConstants.paddingL),
            vertical: context.h(AppConstants.paddingL),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.h(20)),
                Row(
                  children: [
                    Icon(Icons.bloodtype, color: AppColors.primary, size: context.w(28)),
                    SizedBox(width: context.w(6)),
                    Text(AppConstants.appName,
                        style: AppTextStyles.heading3.copyWith(fontSize: context.sp(20))),
                  ],
                ),
                SizedBox(height: context.h(AppConstants.paddingXL)),
                Text('Welcome Back', style: AppTextStyles.heading1.copyWith(fontSize: context.sp(26))),
                SizedBox(height: context.h(4)),
                Text('Login to your account',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
                SizedBox(height: context.h(AppConstants.paddingXL)),

                CustomTextField(
                  label: 'Email or Phone Number',
                  hint: 'Enter your email or phone',
                  prefixIcon: Icons.person_outline,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Email or phone is required' : null,
                ),
                SizedBox(height: context.h(AppConstants.paddingM)),

                CustomTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline,
                  controller: _passwordController,
                  isPassword: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                SizedBox(height: context.h(AppConstants.paddingS)),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: context.w(20), height: context.w(20),
                          child: Checkbox(
                            value: _rememberMe,
                            activeColor: AppColors.primary,
                            onChanged: (val) => setState(() => _rememberMe = val ?? false),
                          ),
                        ),
                        SizedBox(width: context.w(6)),
                        Text('Remember Me', style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(12))),
                      ],
                    ),
                    CustomButton(
                      label: 'Forgot Password?',
                      type: CustomButtonType.text,
                      width: context.w(130),
                      onPressed: () {
                        // TODO: navigate to the forgot-password screen once it is built
                      },
                    ),
                  ],
                ),
                SizedBox(height: context.h(AppConstants.paddingL)),

                CustomButton(label: 'Login', isLoading: isLoading, onPressed: isLoading ? null : _handleLogin),
                SizedBox(height: context.h(AppConstants.paddingL)),

                Row(
                  children: [
                    Expanded(child: Divider(color: AppColors.divider)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.w(AppConstants.paddingS)),
                      child: Text('or continue with',
                          style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(11))),
                    ),
                    Expanded(child: Divider(color: AppColors.divider)),
                  ],
                ),
                SizedBox(height: context.h(AppConstants.paddingL)),
                _googleLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SocialLoginRow(onGoogleTap: _googleSignIn),
                SizedBox(height: context.h(AppConstants.paddingXL)),

                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ",
                          style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
                      CustomButton(
                        label: 'Sign Up',
                        type: CustomButtonType.text,
                        width: context.w(70),
                        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.signup),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _friendlyAuthError(Object error) {
  final msg = error.toString();
  if (msg.contains('user-not-found') ||
      msg.contains('wrong-password') ||
      msg.contains('invalid-credential')) {
    return 'Incorrect email or password.';
  }
  if (msg.contains('network-request-failed')) {
    return 'Please check your internet connection.';
  }
  return 'Something went wrong. Please try again.';
}