import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifelink/features/profile/profile_provider.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/settings_tile.dart';
import '../../shared/widgets/user_avatar.dart';
import '../auth/auth_provider.dart';
import '../home/home_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final userName = ref.watch(userNameProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Tap on the avatar to choose a new photo
                  UserAvatar(
                    radius: context.w(28),
                    editable: true,
                  ),
                  SizedBox(width: context.w(AppConstants.paddingM)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.displayName ?? userName,
                          style: AppTextStyles.heading2.copyWith(fontSize: context.sp(18))),
                      Text(user?.email ?? '',
                          style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(12))),
                    ],
                  ),
                ],
              ),
              SizedBox(height: context.h(AppConstants.paddingL)),

              Expanded(
                child: ListView(
                  children: [
                    SettingsTile(
                      icon: Icons.person_outline,
                      label: 'My Information',
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.myInformation),
                    ),
                    SettingsTile(
                      icon: Icons.list_alt_outlined,
                      label: 'My Requests',
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.myRequests),
                    ),
                    SettingsTile(
                      icon: Icons.history,
                      label: 'Donor History',
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.donorHistory),
                    ),
                    SettingsTile(
                      icon: Icons.notifications_none,
                      label: 'Notifications',
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
                    ),
                    SettingsTile(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
                    ),
                    SettingsTile(
                      icon: Icons.help_outline,
                      label: 'Help & Support',
                      onTap: () {},
                    ),
                    Divider(color: AppColors.divider),
                    SettingsTile(
                      icon: Icons.logout,
                      label: 'Logout',
                      iconColor: AppColors.danger,
                      onTap: () async {
                        final uid = ref.read(authStateProvider).value?.uid;
                        if (uid != null) await ref.read(presenceServiceProvider).setOffline(uid);
                        await ref.read(authServiceProvider).signOut();
                        if (context.mounted) {
                          Navigator.of(context)
                              .pushNamedAndRemoveUntil(AppRoutes.login, (r) => false);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}