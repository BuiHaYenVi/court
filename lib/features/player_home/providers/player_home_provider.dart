import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/sport_type.dart';
import '../../../core/network/api_exception.dart';
import '../models/court_model.dart';
import '../models/court_sort_option.dart';
import '../services/player_home_service.dart';

class PlayerHomeProvider extends ChangeNotifier {
  PlayerHomeProvider({
    required this._service,
    Duration? searchDebounce,
  }) : _searchDebounce = searchDebounce ?? AppConstants.searchDebounce;

  final PlayerHomeService _service;
  final Duration _searchDebounce;

  List<CourtModel> _courts = <CourtModel>[];
  List<CourtModel> _favoriteCourts = <CourtModel>[];
  SportType _selectedSport = SportType.all;
  String _searchQuery = '';
  String _currentArea = AppConstants.defaultArea;
  CourtSortOption _sortOption = CourtSortOption.recommended;
  bool _isLoading = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  bool _hasUnreadNotifications = true;
  bool _isDisposed = false;
  Timer? _debounceTimer;
  int _requestId = 0;

  List<CourtModel> get courts => List<CourtModel>.unmodifiable(_courts);
  List<CourtModel> get favoriteCourts =>
      List<CourtModel>.unmodifiable(_favoriteCourts);
  SportType get selectedSport => _selectedSport;
  String get searchQuery => _searchQuery;
  String get currentArea => _currentArea;
  CourtSortOption get sortOption => _sortOption;
  bool get isLoading => _isLoading;
  bool get hasInitialized => _hasInitialized;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && _errorMessage == null && _courts.isEmpty;
  bool get hasUnreadNotifications => _hasUnreadNotifications;
  bool get hasActiveFilters =>
      _selectedSport != SportType.all ||
      _searchQuery.trim().isNotEmpty ||
      _sortOption != CourtSortOption.recommended;

  Future<void> initialize() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    await loadCourts();
  }

  Future<void> loadCourts() async {
    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final List<CourtModel> result = await _service.fetchCourts(
        sportType: _selectedSport,
        query: _searchQuery,
        area: _currentArea,
        sortBy: _sortOption,
      );
      final List<CourtModel> favorites = await _service.fetchFavoriteCourts();
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _courts = result;
      _favoriteCourts = favorites;
      _errorMessage = null;
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = 'Đã xảy ra lỗi khi tải danh sách sân. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => loadCourts();

  Future<void> selectSport(SportType sportType) async {
    if (_selectedSport == sportType) {
      return;
    }
    _selectedSport = sportType;
    await loadCourts();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_searchDebounce, () {
      if (!_isDisposed) {
        loadCourts();
      }
    });
    _safeNotifyListeners();
  }

  Future<void> selectArea(String area) async {
    if (_currentArea == area) {
      return;
    }
    _currentArea = area;
    await loadCourts();
  }

  Future<void> selectSortOption(CourtSortOption option) async {
    if (_sortOption == option) {
      return;
    }
    _sortOption = option;
    await loadCourts();
  }

  Future<void> resetFilters() async {
    _debounceTimer?.cancel();
    _selectedSport = SportType.all;
    _searchQuery = '';
    _sortOption = CourtSortOption.recommended;
    await loadCourts();
  }

  Future<void> toggleFavorite(String courtId) async {
    final List<CourtModel> previousCourts = List<CourtModel>.from(_courts);
    final List<CourtModel> previousFavorites =
        List<CourtModel>.from(_favoriteCourts);

    CourtModel? target;
    final int courtIndex = _courts.indexWhere((CourtModel c) => c.id == courtId);
    if (courtIndex != -1) {
      target = _courts[courtIndex];
    } else {
      final int favIndex =
          _favoriteCourts.indexWhere((CourtModel c) => c.id == courtId);
      if (favIndex != -1) {
        target = _favoriteCourts[favIndex];
      }
    }

    if (target == null) {
      return;
    }

    final CourtModel optimisticCourt =
        target.copyWith(isFavorite: !target.isFavorite);
    _applyCourtUpdate(optimisticCourt);
    _safeNotifyListeners();

    try {
      final CourtModel syncedCourt = await _service.toggleFavorite(courtId);
      if (_isDisposed) {
        return;
      }
      _applyCourtUpdate(syncedCourt);
      _safeNotifyListeners();
    } catch (_) {
      if (_isDisposed) {
        return;
      }
      _courts = previousCourts;
      _favoriteCourts = previousFavorites;
      _safeNotifyListeners();
    }
  }

  void _applyCourtUpdate(CourtModel updated) {
    final int courtIndex =
        _courts.indexWhere((CourtModel c) => c.id == updated.id);
    if (courtIndex != -1) {
      final List<CourtModel> nextCourts = List<CourtModel>.from(_courts);
      nextCourts[courtIndex] = updated;
      _courts = nextCourts;
    }

    final List<CourtModel> nextFavorites =
        List<CourtModel>.from(_favoriteCourts);
    final int favIndex =
        nextFavorites.indexWhere((CourtModel c) => c.id == updated.id);
    if (updated.isFavorite) {
      if (favIndex == -1) {
        nextFavorites.add(updated);
      } else {
        nextFavorites[favIndex] = updated;
      }
    } else if (favIndex != -1) {
      nextFavorites.removeAt(favIndex);
    }
    _favoriteCourts = nextFavorites;
  }

  void markNotificationsRead() {
    if (!_hasUnreadNotifications) {
      return;
    }
    _hasUnreadNotifications = false;
    _safeNotifyListeners();
  }

  void resetState() {
    _debounceTimer?.cancel();
    _requestId++;
    _courts = <CourtModel>[];
    _favoriteCourts = <CourtModel>[];
    _selectedSport = SportType.all;
    _searchQuery = '';
    _currentArea = AppConstants.defaultArea;
    _sortOption = CourtSortOption.recommended;
    _isLoading = false;
    _hasInitialized = false;
    _errorMessage = null;
    _hasUnreadNotifications = true;
    _safeNotifyListeners();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
