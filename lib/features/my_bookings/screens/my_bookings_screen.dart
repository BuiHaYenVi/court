import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../models/my_booking_model.dart';
import '../providers/my_bookings_provider.dart';
import '../widgets/booking_segmented_tabs.dart';
import '../widgets/my_booking_card.dart';
import '../widgets/qr_checkin_modal.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<MyBookingsProvider>().initialize();
    });
  }

  Future<void> _openCancelOrRescheduleSheet(MyBookingItem booking) async {
    final _BookingActionChoice? choice =
        await showModalBottomSheet<_BookingActionChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (BuildContext sheetContext) {
        return _CancelRescheduleSheet(booking: booking);
      },
    );

    if (!mounted || choice == null) {
      return;
    }

    final MyBookingsProvider provider = context.read<MyBookingsProvider>();
    if (choice == _BookingActionChoice.cancel) {
      final CancelBookingResult? result =
          await provider.cancelBooking(booking.id);
      if (!mounted) {
        return;
      }
      final String message = result != null
          ? 'Đã hủy đơn ${booking.bookingCode} • Hoàn ${CurrencyFormatter.formatVnd(result.refundAmount)} (${result.refundPercent}%)'
          : (provider.actionErrorMessage ??
              'Không thể hủy lịch lúc này. Vui lòng thử lại.');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final _RescheduleSelection? selection =
        await showModalBottomSheet<_RescheduleSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (_) => _ReschedulePickerSheet(
        booking: booking,
        provider: provider,
      ),
    );
    if (!mounted || selection == null) {
      return;
    }

    final bool rescheduled = await provider.rescheduleBooking(
      booking.id,
      playDate: selection.playDate,
      slots: selection.slots,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            rescheduled
                ? 'Đã đổi lịch thành công cho đơn ${booking.bookingCode}.'
                : (provider.actionErrorMessage ??
                    'Không thể đổi lịch lúc này. Vui lòng thử lại.'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final MyBookingsProvider provider = context.watch<MyBookingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Lịch của tôi',
                            style: AppTextStyles.screenHeaderTitle,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            '${provider.upcomingCount} lịch sắp tới',
                            style: AppTextStyles.paymentBadge,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: BookingSegmentedTabs(
                      selectedTab: provider.selectedTab,
                      onTabSelected: provider.selectTab,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadBookings,
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(MyBookingsProvider provider) {
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: const <Widget>[
          AppLoadingView(itemCount: 2),
        ],
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        children: <Widget>[
          AppErrorView(
            message: provider.errorMessage!,
            onRetry: provider.retry,
          ),
        ],
      );
    }

    if (provider.isEmpty) {
      final (String title, String message) = switch (provider.selectedTab) {
        BookingTabStatus.upcoming => (
            'Chưa có lịch sắp tới',
            'Bạn chưa có lịch đặt sân nào sắp diễn ra. Hãy tìm sân và đặt ngay.',
          ),
        BookingTabStatus.completed => (
            'Chưa có lịch đã hoàn thành',
            'Các trận đấu đã hoàn tất của bạn sẽ được lưu trữ tại đây.',
          ),
        BookingTabStatus.cancelled => (
            'Chưa có lịch đã hủy',
            'Danh sách các đơn đặt sân đã hủy sẽ hiển thị tại đây.',
          ),
      };

      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        children: <Widget>[
          AppEmptyView(
            title: title,
            message: message,
            icon: Icons.calendar_today_rounded,
          ),
        ],
      );
    }

    final List<MyBookingItem> bookings = provider.filteredBookings;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (BuildContext context, int index) {
        final MyBookingItem booking = bookings[index];
        return MyBookingCard(
          booking: booking,
          onShowQrTap: () => QrCheckinModal.show(context, booking: booking),
          onCancelOrRescheduleTap:
              booking.tabStatus == BookingTabStatus.upcoming
                  ? () => _openCancelOrRescheduleSheet(booking)
                  : null,
        );
      },
    );
  }
}

enum _BookingActionChoice {
  reschedule,
  cancel,
}

class _RescheduleSelection {
  const _RescheduleSelection({
    required this.playDate,
    required this.slots,
  });

  final String playDate;
  final List<RescheduleSlotOption> slots;
}

class _CancelRescheduleSheet extends StatelessWidget {
  const _CancelRescheduleSheet({required this.booking});

  final MyBookingItem booking;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Hủy / Đổi lịch (${booking.bookingCode})',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 6),
            Text(
              '${booking.courtName} • ${booking.timeLabel}',
              style: AppTextStyles.cardSubtitle,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: AppRadius.inputBorder,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Chính sách hoàn tiền bậc thang',
                        style: AppTextStyles.depositLabel,
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  _RefundTierRow(
                    condition: 'Hủy trước 48 giờ trở lên',
                    refund: 'Hoàn 100%',
                    style: AppTextStyles.policyRefundFull,
                  ),
                  SizedBox(height: 8),
                  _RefundTierRow(
                    condition: 'Hủy trước 24 – dưới 48 giờ',
                    refund: 'Hoàn 70%',
                    style: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 8),
                  _RefundTierRow(
                    condition: 'Hủy trước 12 – dưới 24 giờ',
                    refund: 'Hoàn 50%',
                    style: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 8),
                  _RefundTierRow(
                    condition: 'Hủy trước 6 – dưới 12 giờ',
                    refund: 'Hoàn 30%',
                    style: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 8),
                  _RefundTierRow(
                    condition: 'Hủy dưới 6 giờ hoặc no-show',
                    refund: 'Hoàn 0%',
                    style: AppTextStyles.policyRefundNone,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pop(_BookingActionChoice.cancel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                  textStyle: AppTextStyles.destructiveButtonLabel,
                ),
                child: const Text('Xác nhận hủy lịch'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: AppColors.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.buttonBorder,
                  side: BorderSide(color: AppColors.border, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context)
                      .pop(_BookingActionChoice.reschedule),
                  child: const SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        'Đổi lịch chơi',
                        style: AppTextStyles.locationTitle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReschedulePickerSheet extends StatefulWidget {
  const _ReschedulePickerSheet({
    required this.booking,
    required this.provider,
  });

  final MyBookingItem booking;
  final MyBookingsProvider provider;

  @override
  State<_ReschedulePickerSheet> createState() => _ReschedulePickerSheetState();
}

class _ReschedulePickerSheetState extends State<_ReschedulePickerSheet> {
  late final List<DateTime> _dates;
  late DateTime _selectedDate;
  List<RescheduleSlotOption> _availableSlots = <RescheduleSlotOption>[];
  final List<RescheduleSlotOption> _selectedSlots = <RescheduleSlotOption>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    final DateTime start = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    _dates = List<DateTime>.generate(
      7,
      (int i) => start.add(Duration(days: i)),
    );
    _selectedDate = _dates.first;
    _loadSlots();
  }

  String _formatDateId(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatDateChip(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  Future<void> _loadSlots() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _selectedSlots.clear();
    });

    try {
      final List<RescheduleSlotOption> slots =
          await widget.provider.loadAvailableSlotsForReschedule(
        venueId: widget.booking.venueId,
        playDate: _formatDateId(_selectedDate),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _availableSlots = slots;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Không thể tải khung giờ trống. Vui lòng thử lại.';
        _isLoading = false;
      });
    }
  }

  void _toggleSlot(RescheduleSlotOption slot) {
    final int requiredCount = widget.booking.slotCount;
    setState(() {
      final int existingIndex =
          _selectedSlots.indexWhere((RescheduleSlotOption s) => s.id == slot.id);
      if (existingIndex != -1) {
        _selectedSlots.removeAt(existingIndex);
      } else if (_selectedSlots.length < requiredCount) {
        _selectedSlots.add(slot);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final int requiredCount = widget.booking.slotCount;
    final bool canSubmit = _selectedSlots.length == requiredCount && !_isLoading;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Chọn lịch mới (${widget.booking.bookingCode})',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 4),
            Text(
              'Chọn đúng $requiredCount khung giờ trống',
              style: AppTextStyles.cardSubtitle,
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _dates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  final DateTime date = _dates[index];
                  final bool isSelected = date == _selectedDate;
                  return ChoiceChip(
                    label: Text(_formatDateChip(date)),
                    selected: isSelected,
                    selectedColor: AppColors.primaryDark,
                    backgroundColor: AppColors.inputFill,
                    labelStyle: isSelected
                        ? AppTextStyles.chipActive
                        : AppTextStyles.chipInactive,
                    onSelected: (_) {
                      if (date == _selectedDate) {
                        return;
                      }
                      setState(() {
                        _selectedDate = date;
                      });
                      _loadSlots();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: _buildSlotArea(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canSubmit
                    ? () {
                        Navigator.of(context).pop(
                          _RescheduleSelection(
                            playDate: _formatDateId(_selectedDate),
                            slots: List<RescheduleSlotOption>.unmodifiable(
                              _selectedSlots,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  disabledBackgroundColor: AppColors.buttonDisabledBackground,
                  minimumSize: const Size(double.infinity, 46),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                ),
                child: Text(
                  'Xác nhận đổi lịch (${_selectedSlots.length}/$requiredCount)',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotArea() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    if (_errorMessage != null) {
      return AppErrorView(
        message: _errorMessage!,
        onRetry: _loadSlots,
      );
    }
    if (_availableSlots.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Không còn khung giờ trống trong ngày này.',
            style: AppTextStyles.cardSubtitle,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _availableSlots.map((RescheduleSlotOption slot) {
          final bool isSelected =
              _selectedSlots.any((RescheduleSlotOption s) => s.id == slot.id);
          return FilterChip(
            label: Text(slot.displayLabel),
            selected: isSelected,
            selectedColor: AppColors.primarySoft,
            checkmarkColor: AppColors.primaryDark,
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: isSelected ? AppColors.primaryDark : AppColors.border,
            ),
            labelStyle: isSelected
                ? AppTextStyles.policyRefundFull
                : AppTextStyles.amenityChip,
            onSelected: (_) => _toggleSlot(slot),
          );
        }).toList(growable: false),
      ),
    );
  }
}

class _RefundTierRow extends StatelessWidget {
  const _RefundTierRow({
    required this.condition,
    required this.refund,
    required this.style,
  });

  final String condition;
  final String refund;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            condition,
            style: AppTextStyles.policyCondition,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          refund,
          style: style,
        ),
      ],
    );
  }
}
