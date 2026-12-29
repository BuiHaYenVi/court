import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static Future<bool> show(BuildContext context) async {
    final bool? result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const RegisterScreen(),
      ),
    );
    return result ?? false;
  }

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final bool success = await authProvider.register(
      fullName: _fullNameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) {
      return;
    }
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = context.watch<AuthProvider>();
    final bool isLoading = authProvider.isLoading;
    final String? errorMessage = authProvider.errorMessage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: isLoading ? null : () => Navigator.of(context).pop(false),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Text(
          'Đăng ký tài khoản',
          style: AppTextStyles.screenHeaderTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorder,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Tạo tài khoản Người chơi',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Đặt sân nhanh chóng, theo dõi lịch chơi và vé QR Check-in.',
                  style: AppTextStyles.cardSubtitle,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Họ và tên',
                  style: AppTextStyles.summaryFieldValue,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _fullNameController,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    hintText: 'VD: Nguyễn Văn A',
                    hintStyle: AppTextStyles.searchHint,
                    filled: true,
                    fillColor: AppColors.inputFill,
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.inputBorder,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Số điện thoại',
                  style: AppTextStyles.summaryFieldValue,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: 'VD: 0912345678',
                    hintStyle: AppTextStyles.searchHint,
                    filled: true,
                    fillColor: AppColors.inputFill,
                    prefixIcon: const Icon(
                      Icons.phone_outlined,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.inputBorder,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Email (tùy chọn)',
                  style: AppTextStyles.summaryFieldValue,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'VD: ten@email.com',
                    hintStyle: AppTextStyles.searchHint,
                    filled: true,
                    fillColor: AppColors.inputFill,
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.inputBorder,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Mật khẩu',
                  style: AppTextStyles.summaryFieldValue,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  enabled: !isLoading,
                  obscureText: _obscurePassword,
                  onSubmitted: (_) => isLoading ? null : _submit(),
                  decoration: InputDecoration(
                    hintText: 'Tối thiểu 6 ký tự',
                    hintStyle: AppTextStyles.searchHint,
                    filled: true,
                    fillColor: AppColors.inputFill,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.inputBorder,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (errorMessage != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.errorSoft,
                      borderRadius: AppRadius.inputBorder,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMessage,
                            style: AppTextStyles.bookingStatusCancelled,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: AppColors.textOnPrimary,
                    disabledBackgroundColor: AppColors.buttonDisabledBackground,
                    minimumSize: const Size(double.infinity, 48),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonBorder,
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.textOnPrimary,
                          ),
                        )
                      : const Text(
                          'Tạo tài khoản',
                          style: AppTextStyles.primaryButton,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
