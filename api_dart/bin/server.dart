import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:sportbooking_api/config/app_config.dart';
import 'package:sportbooking_api/config/database.dart';
import 'package:sportbooking_api/middleware/http_middleware.dart';
import 'package:sportbooking_api/routes/health_routes.dart';

Future<void> main() async {
  final AppConfig config = AppConfig.load();
  final Database database = Database.create(config);

  final Router rootRouter = Router()
    ..mount('/', HealthRoutes(database: database).router.call);

  final Handler handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsMiddleware())
      .addMiddleware(errorHandlerMiddleware())
      .addHandler(rootRouter.call);

  final HttpServer server = await shelf_io.serve(
    handler,
    config.host,
    config.port,
  );

  stdout.writeln(
    'SportBooking API listening on http://${server.address.host}:${server.port}',
  );

  ProcessSignal.sigint.watch().listen((_) async {
    stdout.writeln('Shutting down server...');
    await server.close(force: true);
    await database.close();
    exit(0);
  });
}
