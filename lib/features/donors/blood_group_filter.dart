import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import 'donors_provider.dart';

const _groups = ['All', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

class BloodGroupFilter extends ConsumerWidget {
  const BloodGroupFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedBloodGroupProvider);

    return SizedBox(
      height: context.h(40),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _groups.length,
        separatorBuilder: (_, __) => SizedBox(width: context.w(8)),
        itemBuilder: (context, index) {
          final group = _groups[index];
          final isSelected = group == selected;
          return ChoiceChip(
            label: Text(group, style: TextStyle(fontSize: context.sp(13))),
            selected: isSelected,
            onSelected: (_) => ref.read(selectedBloodGroupProvider.notifier).state = group,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.cardBg,
            labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
            side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.w(AppConstants.radiusPill))),
          );
        },
      ),
    );
  }
}