import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/custome_button.dart';
import 'profile_provider.dart';

const _languages = ['English', 'اردو', 'پښتو'];

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedLanguageProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Select Language', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
          child: Column(
            children: [
              ..._languages.map((lang) => RadioListTile<String>(
                value: lang,
                groupValue: selected,
                activeColor: AppColors.primary,
                title: Text(lang, style: AppTextStyles.bodyLarge.copyWith(fontSize: context.sp(15))),
                onChanged: (val) => ref.read(selectedLanguageProvider.notifier).state = val!,
              )),
              const Spacer(),
              CustomButton(label: 'Save', onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}