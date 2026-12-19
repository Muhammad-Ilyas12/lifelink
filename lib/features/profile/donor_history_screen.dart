import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import 'profile_provider.dart';

class DonorHistoryScreen extends ConsumerWidget {
  const DonorHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(donationHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('My Donor History', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: historyAsync.when(
          data: (list) {
            if (list.isEmpty) {
              return Center(
                child: Text('No donation history yet',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
              );
            }
            return ListView.builder(
              padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final d = list[index];
                return Container(
                  margin: EdgeInsets.only(bottom: context.h(AppConstants.paddingM)),
                  padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: context.w(AppConstants.iconCircleSize),
                        height: context.w(AppConstants.iconCircleSize),
                        decoration: const BoxDecoration(color: AppColors.surfaceTint, shape: BoxShape.circle),
                        child: Icon(Icons.bloodtype, color: AppColors.primary, size: context.w(20)),
                      ),
                      SizedBox(width: context.w(AppConstants.paddingM)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Blood Group: ${d.bloodGroup}',
                                style: AppTextStyles.heading3.copyWith(fontSize: context.sp(14))),
                            Text('Donated on ${d.donatedOn.day}/${d.donatedOn.month}/${d.donatedOn.year}',
                                style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(12))),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: context.w(10), vertical: context.h(4)),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(context.w(AppConstants.radiusPill)),
                        ),
                        child: Text(d.status,
                            style: TextStyle(
                                color: AppColors.success, fontSize: context.sp(11), fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (e, _) => Center(
            child: Text('Could not load donation history',
                style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
          ),
        ),
      ),
    );
  }
}