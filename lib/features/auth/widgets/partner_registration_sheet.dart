import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/auth_provider.dart';

class PartnerRegistrationSheet extends StatefulWidget {
  const PartnerRegistrationSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final bool? result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (_) => const PartnerRegistrationSheet(),
    );
    return result ?? false;
  }

  @override
  State<PartnerRegistrationSheet> createState() =>
      _PartnerRegistrationSheetState();
}

class _PartnerRegistrationSheetState extends State<PartnerRegistrationSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _basePriceController =
      TextEditingController(text: '100000');
  final TextEditingController _peakHourController =
      TextEditingController(text: '17');
  final TextEditingController _peakPriceController =
      TextEditingController(text: '130000');
  final TextEditingController _bankCodeController =
      TextEditingController(text: 'MB');
  final TextEditingController _bankAccountNoController =
      TextEditingController();
  final TextEditingController _bankAccountNameController =
      TextEditingController();
  String _sportType = 'badminton';

  @override
  void dispose() {
    _nameController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    _basePriceController.dispose();
    _peakHourController.dispose();
    _peakPriceController.dispose();
    _bankCodeController.dispose();
    _bankAccountNoController.dispose();
    _bankAccountNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final bool ok = await authProvider.submitPartnerRequest(<String, dynamic>{
      'venueName': _nameController.text.trim(),
      'sportType': _sportType,
      'district': _districtController.text.trim(),
      'city': 'TP. Hồ Chí Minh',
      'address': _addressController.text.trim(),
      'basePrice': int.tryParse(_basePriceController.text.trim()) ?? 0,
      'peakStartHour': int.tryParse(_peakHourController.text.trim()),
      'peakPricePerHour': int.tryParse(_peakPriceController.text.trim()),
      'openHour': 6,
      'closeHour': 22,
      'bankCode': _bankCodeController.text.trim(),
      'bankAccountNo': _bankAccountNoController.text.trim(),
      'bankAccountName': _bankAccountNameController.text.trim(),
    });
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = context.watch<AuthProvider>();
    final bool isLoading = authProvider.isLoading;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.border,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Đăng ký đối tác chủ sân',
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 12),
              _field(_nameController, 'Tên cụm sân'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('Cầu lông'),
                    selected: _sportType == 'badminton',
                    onSelected: (_) =>
                        setState(() => _sportType = 'badminton'),
                  ),
                  ChoiceChip(
                    label: const Text('Pickleball'),
                    selected: _sportType == 'pickleball',
                    onSelected: (_) =>
                        setState(() => _sportType = 'pickleball'),
                  ),
                  ChoiceChip(
                    label: const Text('Bóng đá'),
                    selected: _sportType == 'football',
                    onSelected: (_) => setState(() => _sportType = 'football'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _field(_districtController, 'Quận / Huyện'),
              const SizedBox(height: 8),
              _field(_addressController, 'Địa chỉ cụ thể'),
              const SizedBox(height: 8),
              _field(
                _basePriceController,
                'Giá giờ thường (VNĐ/giờ)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _field(
                      _peakHourController,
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
              Row(
                children: <Widget>[
                  Expanded(
                    child: _field(_bankCodeController, 'Ngân hàng (VD: MB)'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field(
                      _bankAccountNoController,
                      'Số tài khoản',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _field(_bankAccountNameController, 'Tên chủ tài khoản'),
              if (authProvider.errorMessage != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  authProvider.errorMessage!,
                  style: AppTextStyles.bookingStatusCancelled,
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 46),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                ),
                child: Text(isLoading ? 'Đang gửi...' : 'Gửi hồ sơ duyệt'),
              ),
            ],
          ),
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
