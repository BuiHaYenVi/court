import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../providers/admin_provider.dart';

class AdminPartnerRequestsScreen extends StatefulWidget {
  const AdminPartnerRequestsScreen({super.key});

  @override
  State<AdminPartnerRequestsScreen> createState() =>
      _AdminPartnerRequestsScreenState();
}

class _AdminPartnerRequestsScreenState
    extends State<AdminPartnerRequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<AdminProvider>().loadPartnerRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AdminProvider provider = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: const Text(
                'Duyệt hồ sơ đối tác',
                style: AppTextStyles.screenHeaderTitle,
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadPartnerRequests,
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AdminProvider provider) {
    if (provider.isLoading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[AppLoadingView(itemCount: 2)],
      );
    }
    if (provider.errorMessage != null && provider.requests.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          AppErrorView(
            message: provider.errorMessage!,
            onRetry: provider.loadPartnerRequests,
          ),
        ],
      );
    }
    if (provider.requests.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const <Widget>[
          AppEmptyView(
            title: 'Chưa có hồ sơ đối tác',
            message: 'Các yêu cầu đăng ký làm chủ sân sẽ hiển thị tại đây.',
            icon: Icons.storefront_outlined,
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        final Map<String, dynamic> req = provider.requests[index];
        final String status = req['status'] as String? ?? 'pending';
        final int basePrice = (req['basePrice'] as num?)?.toInt() ?? 0;
        final String id = req['id'] as String? ?? '';

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardBorder,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      req['venueName'] as String? ?? '',
                      style: AppTextStyles.cardTitle,
                    ),
                  ),
                  Text(
                    status,
                    style: status == 'approved'
                        ? AppTextStyles.policyRefundFull
                        : (status == 'rejected'
                            ? AppTextStyles.policyRefundNone
                            : AppTextStyles.policyRefundPartial),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${req['applicantName']} • ${req['applicantPhone']}',
                style: AppTextStyles.cardSubtitle,
              ),
              Text(
                '${req['address']} • ${CurrencyFormatter.formatVnd(basePrice)}/giờ',
                style: AppTextStyles.bookingAddressText,
              ),
              if (status == 'pending') ...<Widget>[
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : () async {
                                final bool ok =
                                    await provider.approveRequest(id);
                                if (!context.mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? 'Đã duyệt hồ sơ & nâng cấp Owner!'
                                          : (provider.errorMessage ??
                                              'Lỗi duyệt hồ sơ.'),
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: AppColors.textOnPrimary,
                        ),
                        child: const Text('Duyệt'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : () async {
                                await provider.rejectRequest(
                                  id,
                                  reason: 'Chưa đủ thông tin xác minh',
                                );
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(
                            color: AppColors.slotBookedBorder,
                          ),
                        ),
                        child: const Text('Từ chối'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
