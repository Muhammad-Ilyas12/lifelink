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

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).signUp(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (success && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    }
    if (success && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.verifyEmail,
            (route) => false,
        arguments: {'sendOnOpen': true},
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (err, _) => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_friendlySignupError(err)))),
      );
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Create Account', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(AppConstants.paddingL),
            vertical: context.h(AppConstants.paddingM),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join LifeLink and be a part of something meaningful.',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
                SizedBox(height: context.h(AppConstants.paddingXL)),

                CustomTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  prefixIcon: Icons.person_outline,
                  controller: _nameController,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
                ),
                SizedBox(height: context.h(AppConstants.paddingM)),

                CustomTextField(
                  label: 'Email Address',
                  hint: 'Enter your email',
                  prefixIcon: Icons.email_outlined,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Please enter a valid email';
                    return null;
                  },
                ),
                SizedBox(height: context.h(AppConstants.paddingM)),

                CustomTextField(
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  prefixIcon: Icons.phone_outlined,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    final text = (v ?? '').trim();
                    if (text.isEmpty) return 'Phone number is required';
                    final valid = RegExp(r'^(03\d{9}|\+923\d{9})$').hasMatch(text);
                    return valid ? null : 'Enter a valid number (03XXXXXXXXX)';
                  },
                ),
                SizedBox(height: context.h(AppConstants.paddingM)),

                CustomTextField(
                  label: 'Password',
                  hint: 'Create a password',
                  prefixIcon: Icons.lock_outline,
                  controller: _passwordController,
                  isPassword: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                SizedBox(height: context.h(AppConstants.paddingM)),

                CustomTextField(
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  prefixIcon: Icons.lock_outline,
                  controller: _confirmPasswordController,
                  isPassword: true,
                  validator: (v) =>
                  (v != _passwordController.text) ? 'Passwords do not match' : null,
                ),
                SizedBox(height: context.h(AppConstants.paddingXL)),

                CustomButton(label: 'Sign Up', isLoading: isLoading, onPressed: isLoading ? null : _handleSignup),
                SizedBox(height: context.h(AppConstants.paddingL)),

                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account? ',
                          style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
                      CustomButton(
                        label: 'Login',
                        type: CustomButtonType.text,
                        width: context.w(60),
                        onPressed: () => Navigator.of(context).pop(),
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

String _friendlySignupError(Object error) {
  final msg = error.toString();
  if (msg.contains('email-already-in-use')) return 'This email is already registered.';
  if (msg.contains('weak-password')) return 'Password is too weak.';
  if (msg.contains('network-request-failed')) {
    return 'Please check your internet connection.';
  }
  return 'Something went wrong. Please try again.';
}