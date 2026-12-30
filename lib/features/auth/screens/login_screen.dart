import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.isModal = false,
  });

  final bool isModal;

  static Future<bool> show(BuildContext context) async {
    final bool? result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const LoginScreen(isModal: true),
      ),
    );
    return result ?? false;
  }

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoAccount({
    required String identifier,
    required String password,
  }) {
    _identifierController.text = identifier;
    _passwordController.text = password;
    context.read<AuthProvider>().clearError();
  }

  Future<void> _submit() async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final bool success = await authProvider.login(
      identifier: _identifierController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) {
      return;
    }
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openRegister() async {
    context.read<AuthProvider>().clearError();
    final bool registered = await RegisterScreen.show(context);
    if (!mounted) {
      return;
    }
    if (registered) {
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
        leading: widget.isModal
            ? IconButton(
                onPressed: isLoading ? null : () => Navigator.of(context).pop(false),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textPrimary,
                ),
              )
            : null,
        title: const Text(
          'Đăng nhập',
          style: AppTextStyles.screenHeaderTitle,
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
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
                      'Chào mừng trở lại SportBooking',
                      style: AppTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Đăng nhập để đặt sân, lưu sân yêu thích hoặc quản lý lịch sân.',
                      style: AppTextStyles.cardSubtitle,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Số điện thoại hoặc Email',
                      style: AppTextStyles.summaryFieldValue,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _identifierController,
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Nhập SĐT hoặc email',
                        hintStyle: AppTextStyles.searchHint,
                        filled: true,
                        fillColor: AppColors.inputFill,
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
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
                        hintText: 'Nhập mật khẩu',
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
                        disabledBackgroundColor:
                            AppColors.buttonDisabledBackground,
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
                              'Đăng nhập',
                              style: AppTextStyles.primaryButton,
                            ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text(
                          'Chưa có tài khoản? ',
                          style: AppTextStyles.cardSubtitle,
                        ),
                        TextButton(
                          onPressed: isLoading ? null : _openRegister,
                          child: const Text(
                            'Đăng ký ngay',
                            style: AppTextStyles.policyRefundFull,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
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
                      'Điền nhanh tài khoản demo',
                      style: AppTextStyles.locationTitle,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => _fillDemoAccount(
                                      identifier: '0903842190',
                                      password: 'Player@123',
                                    ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryDark,
                              side: const BorderSide(color: AppColors.primary),
                              minimumSize: const Size(0, 44),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.buttonBorder,
                              ),
                            ),
                            icon: const Icon(
                              Icons.sports_tennis_rounded,
                              size: 18,
                            ),
                            label: const Text('Player'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => _fillDemoAccount(
                                      identifier: '0909111222',
                                      password: 'Owner@123',
                                    ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.slotHeldText,
                              side: const BorderSide(color: AppColors.slotHeld),
                              minimumSize: const Size(0, 44),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.buttonBorder,
                              ),
                            ),
                            icon: const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                            ),
                            label: const Text('Owner'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: isLoading
                            ? null
                            : () => _fillDemoAccount(
                                  identifier: '0900000000',
                                  password: 'Admin@123',
                                ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          minimumSize: const Size(0, 44),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.buttonBorder,
                          ),
                        ),
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 18,
                        ),
                        label: const Text('Admin'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
