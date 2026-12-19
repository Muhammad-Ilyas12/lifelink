import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/custome_button.dart';
import '../../shared/widgets/user_avatar.dart';
import '../home/home_provider.dart';
import 'donor_model.dart';

class DonorDetailsScreen extends ConsumerWidget {
  final DonorModel donor;

  const DonorDetailsScreen({super.key, required this.donor});

  Future<void> _call() async => launchUrl(Uri.parse('tel:${donor.phone ?? ''}'));

  Future<void> _whatsapp() async {
    final formatted = _toInternationalFormat(donor.phone ?? '');
    final url = Uri.parse('https://wa.me/$formatted');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _message() async {
    launchUrl(Uri.parse('sms:${donor.phone ?? ''}'));
  }

  String _toInternationalFormat(String phone) {
    final digitsOnly = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.startsWith('0')) {
      return '92${digitsOnly.substring(1)}';
    }
    return digitsOnly;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnlineAsync = ref.watch(onlineStatusProvider(donor.id));
    final isOnline = isOnlineAsync.value ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Donor Details',
            style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
          child: Column(
            children: [
              UserAvatar(
                uid: donor.id,
                name: donor.name,
                radius: context.w(48),
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),
              Text(donor.name,
                  style: AppTextStyles.heading2.copyWith(fontSize: context.sp(20))),
              Text('${donor.bloodGroup ?? '-'} • ${donor.gender ?? '-'} • ${donor.age ?? '-'} years',
                  style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
              SizedBox(height: context.h(6)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified, color: AppColors.info, size: context.w(16)),
                  SizedBox(width: context.w(4)),
                  Text('Verified Donor',
                      style: TextStyle(color: AppColors.info, fontSize: context.sp(12))),
                ],
              ),
              SizedBox(height: context.h(AppConstants.paddingL)),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _actionIcon(context, Icons.call_outlined, 'Call', _call),
                  _actionIcon(context, Icons.chat_bubble_outline, 'WhatsApp', _whatsapp),
                  _actionIcon(context, Icons.message_outlined, 'Message', _message),
                ],
              ),
              SizedBox(height: context.h(AppConstants.paddingL)),

              _infoRow(context, Icons.location_on_outlined, 'Location',
                  donor.hospitalArea?.isNotEmpty == true ? donor.hospitalArea! : 'Not specified'),
              Divider(color: AppColors.divider),
              _infoRow(context, Icons.access_time, 'Availability',
                  isOnline ? 'Online Now' : 'Offline'),
              Divider(color: AppColors.divider),

              SizedBox(height: context.h(AppConstants.paddingL)),
              CustomButton(
                label: 'Request This Donor',
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.requestBlood,
                    arguments: {'uid': donor.id, 'name': donor.name},
                  );
                },
              ),
              SizedBox(height: context.h(AppConstants.paddingXS)),
              CustomButton(
                label: 'Track on Map',
                type: CustomButtonType.outline,
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRoutes.liveTracking,
                  arguments: donor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionIcon(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: context.w(48),
            height: context.w(48),
            decoration: const BoxDecoration(
                color: AppColors.surfaceTint, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary, size: context.w(22)),
          ),
          SizedBox(height: context.h(4)),
          Text(label,
              style: TextStyle(fontSize: context.sp(11), color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.h(10)),
      child: Row(
        children: [
          Icon(icon, size: context.w(18), color: AppColors.textHint),
          SizedBox(width: context.w(AppConstants.paddingS)),
          Text(label,
              style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
          const Spacer(),
          Text(value,
              style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: context.sp(13),
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}