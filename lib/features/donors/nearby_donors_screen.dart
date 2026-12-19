import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/donor_card.dart';
import 'blood_group_filter.dart';
import 'donors_provider.dart';

class NearbyDonorsScreen extends ConsumerWidget {
  const NearbyDonorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donorsAsync = ref.watch(filteredDonorsProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nearby Donors', style: AppTextStyles.heading2.copyWith(fontSize: context.sp(20))),
              SizedBox(height: context.h(AppConstants.paddingM)),

              TextField(
                onChanged: (val) => ref.read(donorSearchQueryProvider.notifier).state = val,
                style: TextStyle(fontSize: context.sp(14)),
                decoration: InputDecoration(
                  hintText: 'Search donors by name',
                  prefixIcon: Icon(Icons.search, size: context.w(20)),
                  filled: true,
                  fillColor: AppColors.cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),

              const BloodGroupFilter(),
              SizedBox(height: context.h(AppConstants.paddingM)),

              Expanded(
                child: donorsAsync.when(
                  data: (donors) {
                    if (donors.isEmpty) {
                      return Center(
                        child: Text('No donors found',
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
                      );
                    }
                    return ListView.builder(
                      itemCount: donors.length,
                      itemBuilder: (context, index) {
                        final donor = donors[index];
                        return DonorCard(
                          donor: donor,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.donorDetails,
                            arguments: donor,
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  error: (e, _) => Center(
                    child: Text('Could not load donors',
                        style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}