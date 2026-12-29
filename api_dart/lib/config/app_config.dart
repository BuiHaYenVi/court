import 'package:dotenv/dotenv.dart';

class AppConfig {
  const AppConfig({
    required this.host,
    required this.port,
    required this.dbHost,
    required this.dbPort,
    required this.dbName,
    required this.dbUser,
    required this.dbPassword,
    required this.dbUseSsl,
    required this.jwtSecret,
    required this.passwordSalt,
    required this.vietqrWebhookSecret,
    required this.holdDurationMinutes,
    required this.bankBin,
    required this.bankName,
    required this.bankAccountNo,
    required this.bankAccountName,
  });

  final String host;
  final int port;
  final String dbHost;
  final int dbPort;
  final String dbName;
  final String dbUser;
  final String dbPassword;
  final bool dbUseSsl;
  final String jwtSecret;
  final String passwordSalt;
  final String vietqrWebhookSecret;
  final int holdDurationMinutes;
  final String bankBin;
  final String bankName;
  final String bankAccountNo;
  final String bankAccountName;

  factory AppConfig.load() {
    final DotEnv env = DotEnv(includePlatformEnvironment: true)..load();

    String read(String key, String fallback) {
      final String? value = env[key];
      if (value == null || value.trim().isEmpty) {
        return fallback;
      }
      return value.trim();
    }

    return AppConfig(
      host: read('HOST', '0.0.0.0'),
      port: int.tryParse(read('PORT', '8080')) ?? 8080,
      dbHost: read('DB_HOST', '127.0.0.1'),
      dbPort: int.tryParse(read('DB_PORT', '5432')) ?? 5432,
      dbName: read('DB_NAME', 'sportbooking'),
      dbUser: read('DB_USER', 'postgres'),
      dbPassword: read('DB_PASSWORD', 'postgres_dev_password'),
      dbUseSsl: read('DB_SSL_MODE', 'disable').toLowerCase() == 'require',
      jwtSecret: read('JWT_SECRET', 'change_me_dev_jwt_secret_key_2026'),
      passwordSalt: read('PASSWORD_SALT', 'sportbooking_salt'),
      vietqrWebhookSecret:
          read('VIETQR_WEBHOOK_SECRET', 'change_me_dev_webhook_secret'),
      holdDurationMinutes:
          int.tryParse(read('HOLD_DURATION_MINUTES', '10')) ?? 10,
      bankBin: read('BANK_BIN', '970422'),
      bankName: read('BANK_NAME', 'MB Bank (Quân Đội)'),
      bankAccountNo: read('BANK_ACCOUNT_NO', ''),
      bankAccountName: read('BANK_ACCOUNT_NAME', 'SPORTBOOKING'),
    );
  }
}
