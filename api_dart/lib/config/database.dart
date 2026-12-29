import 'package:postgres/postgres.dart';

import 'app_config.dart';

class Database {
  Database._(this._pool);

  final Pool<void> _pool;

  Pool<void> get pool => _pool;

  static Database create(AppConfig config) {
    final Endpoint endpoint = Endpoint(
      host: config.dbHost,
      port: config.dbPort,
      database: config.dbName,
      username: config.dbUser,
      password: config.dbPassword,
    );

    final PoolSettings settings = PoolSettings(
      maxConnectionCount: 10,
      sslMode: config.dbUseSsl ? SslMode.require : SslMode.disable,
      connectTimeout: const Duration(seconds: 5),
      queryTimeout: const Duration(seconds: 10),
    );

    return Database._(Pool<void>.withEndpoints(<Endpoint>[endpoint], settings: settings));
  }

  Future<bool> ping() async {
    final Result result = await _pool.execute('SELECT 1 AS ok');
    return result.isNotEmpty;
  }

  Future<void> close() async {
    await _pool.close();
  }
}
