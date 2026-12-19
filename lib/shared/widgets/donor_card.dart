import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../features/donors/donor_model.dart';
import '../../features/home/home_provider.dart';
import 'user_avatar.dart';

class DonorCard extends ConsumerWidget {
  final DonorModel donor;
  final VoidCallback onTap;

  const DonorCard({super.key, required this.donor, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnlineAsync = ref.watch(onlineStatusProvider(donor.id));
    final isOnline = isOnlineAsync.value ?? false;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
      child: Container(
        margin: EdgeInsets.only(bottom: context.h(AppConstants.paddingM)),
        padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            UserAvatar(
              uid: donor.id,
              name: donor.name,
              radius: context.w(26),
              loadPhoto: false, // set to true to show photos in the list too
            ),
            SizedBox(width: context.w(AppConstants.paddingM)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(donor.name, style: AppTextStyles.heading3.copyWith(fontSize: context.sp(15))),
                  Text('${donor.gender ?? '-'} • ${donor.age ?? '-'} years',
                      style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(12))),
                  SizedBox(height: context.h(4)),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: context.w(12), color: AppColors.textHint),
                      SizedBox(width: context.w(2)),
                      Text(donor.hospitalArea?.isNotEmpty == true ? donor.hospitalArea! : 'Area not set',
                          style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(11))),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: context.w(10), vertical: context.h(4)),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(context.w(AppConstants.radiusSmall)),
                  ),
                  child: Text(donor.bloodGroup ?? '-',
                      style: TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: context.sp(13))),
                ),
                SizedBox(height: context.h(6)),
                Row(
                  children: [
                    Container(
                      width: context.w(7),
                      height: context.w(7),
                      decoration: BoxDecoration(
                        color: isOnline ? AppColors.success : AppColors.textHint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: context.w(4)),
                    Text(
                      isOnline ? 'Available' : 'Offline',
                      style: TextStyle(fontSize: context.sp(10), color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}