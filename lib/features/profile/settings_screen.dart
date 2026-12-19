import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/settings_tile.dart';
import '../auth/auth_provider.dart';
import 'profile_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);
    final language = ref.watch(selectedLanguageProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Settings', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
          child: ListView(
            children: [
              SettingsTile(icon: Icons.person_outline, label: 'Account Settings', onTap: () {}),
              SettingsTile(
                icon: Icons.notifications_none,
                label: 'Notifications',
                trailing: Switch(
                  value: notificationsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) => ref.read(notificationsEnabledProvider.notifier).state = val,
                ),
              ),
              SettingsTile(
                icon: Icons.location_on_outlined,
                label: 'Location',
                trailing: Text('Peshawar, KP', style: TextStyle(fontSize: context.sp(12), color: AppColors.textHint)),
              ),
              SettingsTile(
                icon: Icons.language,
                label: 'Language',
                trailing: Text(language, style: TextStyle(fontSize: context.sp(12), color: AppColors.textHint)),
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.language),
              ),
              SettingsTile(icon: Icons.privacy_tip_outlined, label: 'Privacy & Security', onTap: () {}),
              SettingsTile(icon: Icons.help_outline, label: 'Help & Support', onTap: () {}),
              SettingsTile(
                icon: Icons.info_outline,
                label: 'About Us',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.aboutUs),
              ),
              Divider(color: AppColors.divider),
              SettingsTile(
                icon: Icons.logout,
                label: 'Logout',
                iconColor: AppColors.danger,
                onTap: () async {
                  await ref.read(authServiceProvider).signOut();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (r) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}