import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../services/owner_bookings_service.dart';

class OwnerVenueSettingsScreen extends StatefulWidget {
  const OwnerVenueSettingsScreen({
    super.key,
    required this.venueId,
    required this.venueName,
  });

  final String venueId;
  final String venueName;

  @override
  State<OwnerVenueSettingsScreen> createState() =>
      _OwnerVenueSettingsScreenState();
}

class _OwnerVenueSettingsScreenState extends State<OwnerVenueSettingsScreen> {
  late final TextEditingController _nameController;
  final TextEditingController _basePriceController = TextEditingController();
  final TextEditingController _peakStartController = TextEditingController();
  final TextEditingController _peakPriceController = TextEditingController();
  final TextEditingController _bankCodeController = TextEditingController();
  final TextEditingController _bankAccountNoController =
      TextEditingController();
  final TextEditingController _bankAccountNameController =
      TextEditingController();

  List<Map<String, dynamic>> _payouts = <Map<String, dynamic>>[];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.venueName);
    _loadPayouts();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _basePriceController.dispose();
    _peakStartController.dispose();
    _peakPriceController.dispose();
    _bankCodeController.dispose();
    _bankAccountNoController.dispose();
    _bankAccountNameController.dispose();
    super.dispose();
  }

  Future<void> _loadPayouts() async {
    try {
      final OwnerBookingsService service =
          context.read<OwnerBookingsService>();
      final List<Map<String, dynamic>> payouts = await service.fetchPayouts();
      if (!mounted) {
        return;
      }
      setState(() {
        _payouts = payouts;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final OwnerBookingsService service =
          context.read<OwnerBookingsService>();
      final Map<String, dynamic> payload = <String, dynamic>{
        'name': _nameController.text.trim(),
        if (int.tryParse(_basePriceController.text.trim()) != null)
          'basePrice': int.parse(_basePriceController.text.trim()),
        if (int.tryParse(_peakStartController.text.trim()) != null)
          'peakStartHour': int.parse(_peakStartController.text.trim()),
        if (int.tryParse(_peakPriceController.text.trim()) != null)
          'peakPricePerHour': int.parse(_peakPriceController.text.trim()),
        if (_bankCodeController.text.trim().isNotEmpty)
          'bankCode': _bankCodeController.text.trim(),
        if (_bankAccountNoController.text.trim().isNotEmpty)
          'bankAccountNo': _bankAccountNoController.text.trim(),
        if (_bankAccountNameController.text.trim().isNotEmpty)
          'bankAccountName': _bankAccountNameController.text.trim(),
      };
      await service.updateVenue(venueId: widget.venueId, payload: payload);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Đã cập nhật thông tin sân & STK.')),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Không thể cập nhật thông tin sân.')),
        );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Cài đặt sân & Đối soát',
          style: AppTextStyles.sectionTitle,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.cardBorder,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'Thông tin & giá sân',
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 10),
                  _field(_nameController, 'Tên cụm sân'),
                  const SizedBox(height: 8),
                  _field(
                    _basePriceController,
                    'Giá giờ thường mới (VNĐ/giờ)',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _field(
                          _peakStartController,
                          'Giờ cao điểm từ',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field(
                          _peakPriceController,
                          'Giá cao điểm',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _field(_bankCodeController, 'Mã ngân hàng (VD: MB)'),
                  const SizedBox(height: 8),
                  _field(
                    _bankAccountNoController,
                    'Số tài khoản nhận đối soát',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  _field(_bankAccountNameController, 'Tên chủ tài khoản'),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: AppColors.textOnPrimary,
                      minimumSize: const Size(double.infinity, 46),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonBorder,
                      ),
                    ),
                    child: Text(_isSaving ? 'Đang lưu...' : 'Lưu cài đặt'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Lịch sử đối soát cuối tuần',
              style: AppTextStyles.cardTitle,
            ),
            const SizedBox(height: 10),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (_payouts.isEmpty)
              const Text(
                'Chưa có kỳ đối soát nào.',
                style: AppTextStyles.cardSubtitle,
              )
            else
              ..._payouts.map((Map<String, dynamic> p) {
                final int net = (p['netPayout'] as num?)?.toInt() ?? 0;
                final int commission =
                    (p['commissionAmount'] as num?)?.toInt() ?? 0;
                final String status = p['status'] as String? ?? 'pending';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.cardBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${p['periodStart']} → ${p['periodEnd']}',
                        style: AppTextStyles.summaryFieldValue,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Thực nhận: ${CurrencyFormatter.formatVnd(net)} • Hoa hồng: ${CurrencyFormatter.formatVnd(commission)}',
                        style: AppTextStyles.cardSubtitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status == 'paid' ? 'Đã chuyển tiền' : 'Chờ chuyển tiền',
                        style: status == 'paid'
                            ? AppTextStyles.policyRefundFull
                            : AppTextStyles.policyRefundPartial,
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
