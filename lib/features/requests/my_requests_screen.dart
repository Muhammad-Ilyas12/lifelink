import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/request_card.dart';
import 'requests_provider.dart';

class MyRequestsScreen extends ConsumerStatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  ConsumerState<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends ConsumerState<MyRequestsScreen> {
  int _tab = 0; // 0 = Received, 1 = Sent

  @override
  Widget build(BuildContext context) {
    final incomingAsync = ref.watch(incomingRequestsProvider);
    final sentAsync = ref.watch(sentRequestsProvider);
    final pendingCount = ref.watch(pendingIncomingCountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Requests')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
            child: Row(
              children: [
                Expanded(
                  child: _TabButton(
                    label: 'Received',
                    badgeCount: pendingCount,
                    isActive: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                ),
                SizedBox(width: context.w(10)),
                Expanded(
                  child: _TabButton(
                    label: 'Sent',
                    isActive: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tab == 0
                ? incomingAsync.when(
              data: (list) => list.isEmpty
                  ? const Center(child: Text('No incoming requests'))
                  : ListView.builder(
                padding: EdgeInsets.all(
                    context.w(AppConstants.paddingM)),
                itemCount: list.length,
                itemBuilder: (_, i) =>
                    RequestCard(request: list[i], isIncoming: true),
              ),
              loading: () =>
              const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            )
                : sentAsync.when(
              data: (list) => list.isEmpty
                  ? const Center(
                  child: Text('You have not sent any requests'))
                  : ListView.builder(
                padding: EdgeInsets.all(
                    context.w(AppConstants.paddingM)),
                itemCount: list.length,
                itemBuilder: (_, i) => RequestCard(
                    request: list[i], isIncoming: false),
              ),
              loading: () =>
              const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;

  const _TabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius:
      BorderRadius.circular(context.w(AppConstants.radiusMedium)),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: context.h(10)),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.cardBg,
          borderRadius:
          BorderRadius.circular(context.w(AppConstants.radiusMedium)),
          border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (badgeCount > 0) ...[
              SizedBox(width: context.w(6)),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: context.w(6), vertical: context.h(1)),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : AppColors.danger,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: context.sp(10),
                    color: isActive ? AppColors.primary : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}