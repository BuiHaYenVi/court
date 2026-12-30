import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:sportbooking_api/config/app_config.dart';
import 'package:sportbooking_api/config/database.dart';
import 'package:sportbooking_api/middleware/http_middleware.dart';
import 'package:sportbooking_api/repositories/admin_repository.dart';
import 'package:sportbooking_api/repositories/auth_repository.dart';
import 'package:sportbooking_api/repositories/booking_repository.dart';
import 'package:sportbooking_api/repositories/owner_repository.dart';
import 'package:sportbooking_api/repositories/partner_repository.dart';
import 'package:sportbooking_api/repositories/venue_repository.dart';
import 'package:sportbooking_api/routes/admin_routes.dart';
import 'package:sportbooking_api/routes/auth_routes.dart';
import 'package:sportbooking_api/routes/booking_routes.dart';
import 'package:sportbooking_api/routes/health_routes.dart';
import 'package:sportbooking_api/routes/owner_routes.dart';
import 'package:sportbooking_api/routes/partner_routes.dart';
import 'package:sportbooking_api/routes/venue_routes.dart';
import 'package:sportbooking_api/services/admin_service.dart';
import 'package:sportbooking_api/services/auth_service.dart';
import 'package:sportbooking_api/services/booking_service.dart';
import 'package:sportbooking_api/services/owner_service.dart';
import 'package:sportbooking_api/services/partner_service.dart';
import 'package:sportbooking_api/services/venue_service.dart';
import 'package:sportbooking_api/utils/password_hasher.dart';

Future<void> main() async {
  final AppConfig config = AppConfig.load();
  final Database database = Database.create(config);

  final PasswordHasher passwordHasher =
      PasswordHasher(salt: config.passwordSalt);
  final AuthRepository authRepository = AuthRepository(database: database);
  final AuthService authService = AuthService(
    repository: authRepository,
    passwordHasher: passwordHasher,
    jwtSecret: config.jwtSecret,
  );

  final VenueRepository venueRepository = VenueRepository(database: database);
  final VenueService venueService = VenueService(repository: venueRepository);

  final BookingRepository bookingRepository =
      BookingRepository(database: database);
  final BookingService bookingService = BookingService(
    repository: bookingRepository,
    config: config,
  );

  final OwnerRepository ownerRepository = OwnerRepository(database: database);
  final OwnerService ownerService = OwnerService(repository: ownerRepository);

  final PartnerRepository partnerRepository =
      PartnerRepository(database: database);
  final PartnerService partnerService =
      PartnerService(repository: partnerRepository);

  final AdminRepository adminRepository = AdminRepository(database: database);
  final AdminService adminService = AdminService(repository: adminRepository);

  final Router v1Router = Router();
  VenueRoutes(
    service: venueService,
    jwtSecret: config.jwtSecret,
    authRepository: authRepository,
  ).register(v1Router);
  BookingRoutes(
    service: bookingService,
    jwtSecret: config.jwtSecret,
    authRepository: authRepository,
  ).register(v1Router);
  OwnerRoutes(
    service: ownerService,
    jwtSecret: config.jwtSecret,
    authRepository: authRepository,
  ).register(v1Router);
  PartnerRoutes(
    service: partnerService,
    jwtSecret: config.jwtSecret,
    authRepository: authRepository,
  ).register(v1Router);
  AdminRoutes(
    service: adminService,
    jwtSecret: config.jwtSecret,
    authRepository: authRepository,
  ).register(v1Router);

  final Router rootRouter = Router()
    ..mount('/', HealthRoutes(database: database).router.call)
    ..mount(
      '/v1/auth/',
      AuthRoutes(
        service: authService,
        jwtSecret: config.jwtSecret,
        authRepository: authRepository,
      ).router.call,
    )
    ..mount('/v1/', v1Router.call);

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
