import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../middleware/auth_middleware.dart';
import '../middleware/http_middleware.dart';
import '../repositories/auth_repository.dart';
import '../services/venue_service.dart';

class VenueRoutes {
  VenueRoutes({
    required VenueService service,
    required String jwtSecret,
    AuthRepository? authRepository,
  })  : _service = service,
        _jwtSecret = jwtSecret,
        _authRepository = authRepository;

  final VenueService _service;
  final String _jwtSecret;
  final AuthRepository? _authRepository;

  Router get router {
    final Router router = Router();
    register(router);
    return router;
  }

  void register(Router router) {

    final Handler listHandler = const Pipeline()
        .addMiddleware(optionalAuthMiddleware(jwtSecret: _jwtSecret))
        .addHandler(_handleListVenues);
    router.get('/venues', listHandler);

    final Handler detailHandler = const Pipeline()
        .addMiddleware(optionalAuthMiddleware(jwtSecret: _jwtSecret))
        .addHandler((Request request) {
      final String idOrSlug = request.params['id'] ?? '';
      return _handleGetVenueDetail(request, idOrSlug);
    });
    router.get('/venues/<id>', detailHandler);

    router.get('/venues/<id>/availability', (Request request, String id) {
      return _handleGetAvailability(request, id);
    });

    final Handler favoriteHandler = const Pipeline()
        .addMiddleware(
          requireAuthMiddleware(
            jwtSecret: _jwtSecret,
            authRepository: _authRepository,
          ),
        )
        .addMiddleware(requireRoleMiddleware('player'))
        .addHandler((Request request) {
      final String idOrSlug = request.params['id'] ?? '';
      return _handleToggleFavorite(request, idOrSlug);
    });
    router.post('/venues/<id>/favorite', favoriteHandler);
  }

  Future<Response> _handleListVenues(Request request) async {
    final Map<String, String> query = request.url.queryParameters;
    final String? userId = request.context[AuthContextKeys.userId] as String?;

    final Map<String, dynamic> result = await _service.listVenues(
      sportType: query['sport'],
      query: query['q'],
      city: query['city'],
      sort: query['sort'],
      userId: userId,
    );
    return jsonResponse(200, result);
  }

  Future<Response> _handleGetVenueDetail(
    Request request,
    String idOrSlug,
  ) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    try {
      final Map<String, dynamic> result = await _service.getVenueDetail(
        idOrSlug,
        userId: userId,
      );
      return jsonResponse(200, result);
    } on VenueException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleGetAvailability(
    Request request,
    String idOrSlug,
  ) async {
    final String? dateParam = request.url.queryParameters['date'];
    try {
      final Map<String, dynamic> result = await _service.getAvailability(
        idOrSlug: idOrSlug,
        dateParam: dateParam,
      );
      return jsonResponse(200, result);
    } on VenueException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  Future<Response> _handleToggleFavorite(
    Request request,
    String idOrSlug,
  ) async {
    final String? userId = request.context[AuthContextKeys.userId] as String?;
    if (userId == null || userId.isEmpty) {
      return errorResponse(
        401,
        code: 'UNAUTHORIZED',
        message: 'Vui lòng đăng nhập để thực hiện thao tác này.',
      );
    }

    try {
      final Map<String, dynamic> result = await _service.toggleFavorite(
        userId: userId,
        idOrSlug: idOrSlug,
      );
      return jsonResponse(200, result);
    } on VenueException catch (error) {
      return errorResponse(
        error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }
}
