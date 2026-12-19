import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifelink/core/router/app_routes.dart';
import 'package:lifelink/features/notifications/notifications_provider.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/stat_badge.dart';
import 'home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(userNameProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App bar row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bloodtype, color: AppColors.primary, size: context.w(26)),
                      SizedBox(width: context.w(6)),
                      Text(AppConstants.appName,
                          style: AppTextStyles.heading3.copyWith(fontSize: context.sp(20))),
                    ],
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final unreadCount = ref.watch(unreadNotificationsCountProvider);
                      return InkWell(
                        onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(Icons.notifications_none, size: context.w(24), color: AppColors.textPrimary),
                            if (unreadCount > 0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: EdgeInsets.all(context.w(3)),
                                  decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                                  constraints: BoxConstraints(minWidth: context.w(16), minHeight: context.w(16)),
                                  child: Text(
                                    unreadCount > 9 ? '9+' : '$unreadCount',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white, fontSize: context.sp(9), fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: context.h(AppConstants.paddingL)),

              Text('Hello, $userName!', style: AppTextStyles.heading2.copyWith(fontSize: context.sp(20))),
              Text('Together we save lives.',
                  style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
              SizedBox(height: context.h(AppConstants.paddingL)),

              // Stats row — Firestore se real-time
              Consumer(
                builder: (context, ref, _) {
                  final totalDonorsAsync = ref.watch(totalDonorsCountProvider);
                  final livesSavedAsync = ref.watch(myLivesSavedProvider);

                  return Row(
                    children: [
                      StatBadge(
                        icon: Icons.groups_outlined,
                        value: totalDonorsAsync.when(
                          data: (count) => '$count',
                          loading: () => '—',
                          error: (_, __) => '—',
                        ),
                        label: 'Total Donors',
                      ),
                      SizedBox(width: context.w(AppConstants.paddingM)),
                      StatBadge(
                        icon: Icons.favorite_outline,
                        value: livesSavedAsync.when(
                          data: (n) => '$n',
                          loading: () => '—',
                          error: (_, __) => '—',
                        ),
                        label: 'Lives Saved',
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: context.h(AppConstants.paddingL)),

              // Quick actions grid (2x2)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: context.h(AppConstants.paddingM),
                crossAxisSpacing: context.w(AppConstants.paddingM),
                childAspectRatio: 1.6,
                children: [
                  _QuickAction(
                    icon: Icons.water_drop_outlined,
                    label: 'New Request',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.requestBlood),
                  ),
                  _QuickAction(
                    icon: Icons.search,
                    label: 'Find Donors',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.findDonors),
                  ),
                  _QuickAction(
                    icon: Icons.list_alt_outlined,
                    label: 'My Requests',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.myRequests),
                  ),
                  _QuickAction(
                    icon: Icons.notifications_none,
                    label: 'Notifications',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
                  ),
                ],
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),

              // Donate Blood banner
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.splashGradient),
                  borderRadius: BorderRadius.circular(context.w(AppConstants.radiusLarge)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.favorite, color: Colors.white, size: context.w(32)),
                    SizedBox(width: context.w(AppConstants.paddingM)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Donate Blood',
                              style: TextStyle(
                                  color: Colors.white, fontSize: context.sp(16), fontWeight: FontWeight.bold)),
                          Text('Save Lives',
                              style: TextStyle(color: Colors.white70, fontSize: context.sp(12))),
                        ],
                      ),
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

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
      child: Container(
        padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: context.w(24)),
            SizedBox(height: context.h(6)),
            Text(label, style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(12))),
          ],
        ),
      ),
    );
  }
}