import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/utils/responsive.dart';
import '../../features/requests/request_model.dart';

class StatusPill extends StatelessWidget {
  final RequestStatus status;
  const StatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late Color color;
    late String label;
    switch (status) {
      case RequestStatus.pending:
        color = AppColors.pending;
        label = 'Pending';
        break;
      case RequestStatus.completed:
        color = AppColors.success;
        label = 'Completed';
        break;
      case RequestStatus.cancelled:
        color = AppColors.danger;
        label = 'Cancelled';
        break;
    }
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: context.w(10), vertical: context.h(4)),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(context.w(20)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: context.sp(11), fontWeight: FontWeight.w600),
      ),
    );
  }
}