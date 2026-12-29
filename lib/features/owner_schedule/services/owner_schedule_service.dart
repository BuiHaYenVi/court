import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/owner_schedule_model.dart';

class OwnerScheduleService {
  OwnerScheduleService({
    required this._apiClient,
    Duration? mockDelay,
    this.simulateError = false,
    this.simulateEmpty = false,
  }) : _mockDelay = mockDelay ?? AppConstants.mockApiDelay;

  final ApiClient _apiClient;
  final Duration _mockDelay;
  final bool simulateError;
  final bool simulateEmpty;

  static const String _venueName = 'Phú Thọ Arena';
  static const String _timeRangeLabel = '17:00 - 21:00';

  final Map<String, OwnerDaySchedule> _scheduleCache =
      <String, OwnerDaySchedule>{};

  String get endpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.ownerScheduleEndpoint}';

  Future<OwnerDaySchedule> fetchDaySchedule(DateTime date) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải lịch sân lúc này. Vui lòng thử lại.',
      );
    }

    final DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    final String key = _dateKey(normalizedDate);

    if (simulateEmpty) {
      return OwnerDaySchedule(
        venueName: _venueName,
        date: normalizedDate,
        timeRangeLabel: _timeRangeLabel,
        totalSessionsToday: 0,
        slots: const <OwnerScheduleSlot>[],
      );
    }

    final OwnerDaySchedule schedule = _scheduleCache.putIfAbsent(
      key,
      () => _buildInitialSchedule(normalizedDate),
    );
    return schedule;
  }

  Future<OwnerDaySchedule> lockSlot({
    required DateTime date,
    required String courtName,
    required String timeLabel,
    required OwnerLockMode mode,
    required String customerNote,
  }) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể cập nhật khóa giờ lúc này. Vui lòng thử lại.',
      );
    }

    final DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    final String key = _dateKey(normalizedDate);
    final OwnerDaySchedule current = _scheduleCache.putIfAbsent(
      key,
      () => _buildInitialSchedule(normalizedDate),
    );

    final List<OwnerScheduleSlot> updatedSlots =
        List<OwnerScheduleSlot>.from(current.slots);
    final int targetIndex = updatedSlots.indexWhere(
      (OwnerScheduleSlot slot) =>
          slot.courtName == courtName && slot.timeLabel == timeLabel,
    );

    if (targetIndex == -1) {
      throw const ApiException(message: 'Không tìm thấy khung giờ cần khóa.');
    }

    final OwnerScheduleSlot previous = updatedSlots[targetIndex];
    final bool wasAvailable = previous.status == OwnerSlotStatus.available;
    final String cleanNote = customerNote.trim().isEmpty
        ? (mode == OwnerLockMode.walkIn ? 'Khách lẻ' : 'Khách cố định')
        : customerNote.trim();

    updatedSlots[targetIndex] = previous.copyWith(
      status: OwnerSlotStatus.lockedWalkIn,
      titleLabel: mode.label,
      subtitleLabel: cleanNote,
      clearRemainingSeconds: true,
    );

    final OwnerDaySchedule updatedSchedule = current.copyWith(
      totalSessionsToday: wasAvailable
          ? current.totalSessionsToday + 1
          : current.totalSessionsToday,
      slots: List<OwnerScheduleSlot>.unmodifiable(updatedSlots),
    );

    _scheduleCache[key] = updatedSchedule;
    return updatedSchedule;
  }

  OwnerDaySchedule _buildInitialSchedule(DateTime date) {
    final String key = _dateKey(date);
    if (key == '2026-12-28') {
      return OwnerDaySchedule(
        venueName: _venueName,
        date: date,
        timeRangeLabel: _timeRangeLabel,
        totalSessionsToday: 18,
        slots: const <OwnerScheduleSlot>[
          OwnerScheduleSlot(
            id: '2026-12-28_17:00_Sân 1',
            courtName: 'Sân 1',
            timeLabel: '17:00',
            status: OwnerSlotStatus.bookedOnline,
            titleLabel: 'Đã đặt',
            subtitleLabel: 'Online',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_17:00_Sân 2',
            courtName: 'Sân 2',
            timeLabel: '17:00',
            status: OwnerSlotStatus.lockedWalkIn,
            titleLabel: 'Walk-in',
            subtitleLabel: 'Anh Khoa',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_17:00_Sân 3',
            courtName: 'Sân 3',
            timeLabel: '17:00',
            status: OwnerSlotStatus.available,
            titleLabel: 'Trống',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_18:00_Sân 1',
            courtName: 'Sân 1',
            timeLabel: '18:00',
            status: OwnerSlotStatus.holding,
            titleLabel: 'Đang giữ',
            remainingSeconds: 492,
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_18:00_Sân 2',
            courtName: 'Sân 2',
            timeLabel: '18:00',
            status: OwnerSlotStatus.bookedOnline,
            titleLabel: 'Đã đặt',
            subtitleLabel: 'M. Tuấn',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_18:00_Sân 3',
            courtName: 'Sân 3',
            timeLabel: '18:00',
            status: OwnerSlotStatus.lockedWalkIn,
            titleLabel: 'Cố định',
            subtitleLabel: 'CLB Q.11',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_19:00_Sân 1',
            courtName: 'Sân 1',
            timeLabel: '19:00',
            status: OwnerSlotStatus.bookedOnline,
            titleLabel: 'Đã đặt',
            subtitleLabel: 'Q. Bảo',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_19:00_Sân 2',
            courtName: 'Sân 2',
            timeLabel: '19:00',
            status: OwnerSlotStatus.bookedOnline,
            titleLabel: 'Đã đặt',
            subtitleLabel: 'M. Tuấn',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_19:00_Sân 3',
            courtName: 'Sân 3',
            timeLabel: '19:00',
            status: OwnerSlotStatus.available,
            titleLabel: 'Trống',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_20:00_Sân 1',
            courtName: 'Sân 1',
            timeLabel: '20:00',
            status: OwnerSlotStatus.available,
            titleLabel: 'Trống',
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_20:00_Sân 2',
            courtName: 'Sân 2',
            timeLabel: '20:00',
            status: OwnerSlotStatus.holding,
            titleLabel: 'Đang giữ',
            remainingSeconds: 279,
          ),
          OwnerScheduleSlot(
            id: '2026-12-28_20:00_Sân 3',
            courtName: 'Sân 3',
            timeLabel: '20:00',
            status: OwnerSlotStatus.available,
            titleLabel: 'Trống',
          ),
        ],
      );
    }

    return OwnerDaySchedule(
      venueName: _venueName,
      date: date,
      timeRangeLabel: _timeRangeLabel,
      totalSessionsToday: 14,
      slots: <OwnerScheduleSlot>[
        OwnerScheduleSlot(
          id: '${key}_17:00_Sân 1',
          courtName: 'Sân 1',
          timeLabel: '17:00',
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
        ),
        OwnerScheduleSlot(
          id: '${key}_17:00_Sân 2',
          courtName: 'Sân 2',
          timeLabel: '17:00',
          status: OwnerSlotStatus.bookedOnline,
          titleLabel: 'Đã đặt',
          subtitleLabel: 'Online',
        ),
        OwnerScheduleSlot(
          id: '${key}_17:00_Sân 3',
          courtName: 'Sân 3',
          timeLabel: '17:00',
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
        ),
        OwnerScheduleSlot(
          id: '${key}_18:00_Sân 1',
          courtName: 'Sân 1',
          timeLabel: '18:00',
          status: OwnerSlotStatus.bookedOnline,
          titleLabel: 'Đã đặt',
          subtitleLabel: 'H. Nam',
        ),
        OwnerScheduleSlot(
          id: '${key}_18:00_Sân 2',
          courtName: 'Sân 2',
          timeLabel: '18:00',
          status: OwnerSlotStatus.lockedWalkIn,
          titleLabel: 'Cố định',
          subtitleLabel: 'CLB Q.11',
        ),
        OwnerScheduleSlot(
          id: '${key}_18:00_Sân 3',
          courtName: 'Sân 3',
          timeLabel: '18:00',
          status: OwnerSlotStatus.holding,
          titleLabel: 'Đang giữ',
          remainingSeconds: 365,
        ),
        OwnerScheduleSlot(
          id: '${key}_19:00_Sân 1',
          courtName: 'Sân 1',
          timeLabel: '19:00',
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
        ),
        OwnerScheduleSlot(
          id: '${key}_19:00_Sân 2',
          courtName: 'Sân 2',
          timeLabel: '19:00',
          status: OwnerSlotStatus.bookedOnline,
          titleLabel: 'Đã đặt',
          subtitleLabel: 'T. Linh',
        ),
        OwnerScheduleSlot(
          id: '${key}_19:00_Sân 3',
          courtName: 'Sân 3',
          timeLabel: '19:00',
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
        ),
        OwnerScheduleSlot(
          id: '${key}_20:00_Sân 1',
          courtName: 'Sân 1',
          timeLabel: '20:00',
          status: OwnerSlotStatus.lockedWalkIn,
          titleLabel: 'Walk-in',
          subtitleLabel: 'Chị Hương',
        ),
        OwnerScheduleSlot(
          id: '${key}_20:00_Sân 2',
          courtName: 'Sân 2',
          timeLabel: '20:00',
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
        ),
        OwnerScheduleSlot(
          id: '${key}_20:00_Sân 3',
          courtName: 'Sân 3',
          timeLabel: '20:00',
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
        ),
      ],
    );
  }

  String _dateKey(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
