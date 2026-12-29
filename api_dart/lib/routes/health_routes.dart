import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../config/database.dart';
import '../middleware/http_middleware.dart';

class HealthRoutes {
  HealthRoutes({required Database database}) : _database = database;

  final Database _database;

  Router get router {
    final Router router = Router();

    router.get('/health', (Request request) async {
      try {
        final bool isConnected = await _database.ping();
        if (!isConnected) {
          return errorResponse(
            503,
            code: 'DB_UNAVAILABLE',
            message: 'Không thể kết nối cơ sở dữ liệu.',
          );
        }
        return jsonResponse(200, <String, dynamic>{
          'status': 'ok',
          'database': 'connected',
          'service': 'sportbooking_api',
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (_) {
        return errorResponse(
          503,
          code: 'DB_CONNECTION_ERROR',
          message: 'Kết nối PostgreSQL thất bại.',
        );
      }
    });

    return router;
  }
}
