import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../features/requests/request_model.dart';
import '../../features/requests/requests_provider.dart';
import 'status_pill.dart';

class RequestCard extends ConsumerWidget {
  final RequestModel request;
  final bool isIncoming;
  const RequestCard({super.key, required this.request, this.isIncoming = false});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Request?'),
        content: const Text('Do you want to withdraw this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(requestDeleteControllerProvider.notifier).delete(request.id);
    }
  }

  Future<void> _respond(WidgetRef ref, RequestStatus status) async {
    await ref
        .read(requestRespondControllerProvider.notifier)
        .respond(request.id, status);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canDelete = !isIncoming && request.status == RequestStatus.pending;
    final canRespond = isIncoming && request.status == RequestStatus.pending;

    return Container(
      margin: EdgeInsets.only(bottom: context.h(AppConstants.paddingM)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius:
              BorderRadius.circular(context.w(AppConstants.radiusMedium)),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: context.w(18),
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Icon(Icons.bloodtype,
                          color: AppColors.primary, size: context.w(18)),
                    ),
                    SizedBox(width: context.w(10)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isIncoming
                                ? '${request.fromName} sent you a request'
                                : 'You requested ${request.toName}',
                            style: AppTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${request.bloodGroup} • ${request.units} unit(s)',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusPill(status: request.status),
                  ],
                ),
                if (request.hospitalName.isNotEmpty) ...[
                  SizedBox(height: context.h(8)),
                  Text(request.hospitalName, style: AppTextStyles.bodySmall),
                ],
                if (canRespond) ...[
                  Divider(height: context.h(20)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => _respond(ref, RequestStatus.cancelled),
                        icon: const Icon(Icons.close, size: 16, color: Colors.red),
                        label: const Text('Cancel',
                            style: TextStyle(color: Colors.red)),
                      ),
                      TextButton.icon(
                        onPressed: () => _respond(ref, RequestStatus.completed),
                        icon: const Icon(Icons.check, size: 16, color: Colors.green),
                        label: const Text('Accept',
                            style: TextStyle(color: Colors.green)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (canDelete)
            Positioned(
              top: context.h(-6),
              right: context.w(-6),
              child: InkWell(
                onTap: () => _confirmDelete(context, ref),
                child: Container(
                  padding: EdgeInsets.all(context.w(5)),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Icon(Icons.close,
                      size: context.w(11), color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}