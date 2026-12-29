import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/owner_schedule_model.dart';

class LockSlotFormResult {
  const LockSlotFormResult({
    required this.mode,
    required this.courtName,
    required this.timeLabel,
    required this.customerNote,
  });

  final OwnerLockMode mode;
  final String courtName;
  final String timeLabel;
  final String customerNote;
}

class LockSlotBottomSheet extends StatefulWidget {
  const LockSlotBottomSheet({
    super.key,
    required this.courtNames,
    required this.timeLabels,
    this.initialCourtName,
    this.initialTimeLabel,
  });

  final List<String> courtNames;
  final List<String> timeLabels;
  final String? initialCourtName;
  final String? initialTimeLabel;

  static Future<LockSlotFormResult?> show(
    BuildContext context, {
    required List<String> courtNames,
    required List<String> timeLabels,
    String? initialCourtName,
    String? initialTimeLabel,
  }) {
    return showModalBottomSheet<LockSlotFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (_) => LockSlotBottomSheet(
        courtNames: courtNames,
        timeLabels: timeLabels,
        initialCourtName: initialCourtName,
        initialTimeLabel: initialTimeLabel,
      ),
    );
  }

  @override
  State<LockSlotBottomSheet> createState() => _LockSlotBottomSheetState();
}

class _LockSlotBottomSheetState extends State<LockSlotBottomSheet> {
  late final TextEditingController _noteController;
  late final FocusNode _noteFocusNode;
  OwnerLockMode _selectedMode = OwnerLockMode.walkIn;
  late String _selectedCourt;
  late String _selectedTime;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
    _noteFocusNode = FocusNode();
    _selectedCourt = widget.initialCourtName ??
        (widget.courtNames.isNotEmpty ? widget.courtNames.first : 'Sân 1');
    _selectedTime = widget.initialTimeLabel ??
        (widget.timeLabels.isNotEmpty ? widget.timeLabels.first : '17:00');
  }

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    Navigator.of(context).pop(
      LockSlotFormResult(
        mode: _selectedMode,
        courtName: _selectedCourt,
        timeLabel: _selectedTime,
        customerNote: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
        child: SingleChildScrollView(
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
              const Text(
                'Khóa giờ / Tạo lịch cố định',
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 14),
              const Text(
                'Loại khóa lịch',
                style: AppTextStyles.depositLabel,
              ),
              const SizedBox(height: 8),
              Row(
                children: OwnerLockMode.values.map((OwnerLockMode mode) {
                  final bool isSelected = mode == _selectedMode;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: mode == OwnerLockMode.walkIn ? 8 : 0,
                      ),
                      child: _SelectableOptionChip(
                        label: mode == OwnerLockMode.walkIn
                            ? 'Walk-in'
                            : 'Lịch cố định',
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedMode = mode;
                          });
                        },
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 14),
              const Text(
                'Chọn sân',
                style: AppTextStyles.depositLabel,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.courtNames.map((String court) {
                  return _SelectableOptionChip(
                    label: court,
                    isSelected: court == _selectedCourt,
                    onTap: () {
                      setState(() {
                        _selectedCourt = court;
                      });
                    },
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 14),
              const Text(
                'Chọn khung giờ',
                style: AppTextStyles.depositLabel,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.timeLabels.map((String time) {
                  return _SelectableOptionChip(
                    label: time,
                    isSelected: time == _selectedTime,
                    onTap: () {
                      setState(() {
                        _selectedTime = time;
                      });
                    },
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 14),
              const Text(
                'Tên khách / Ghi chú',
                style: AppTextStyles.depositLabel,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                focusNode: _noteFocusNode,
                style: AppTextStyles.searchInput,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleSubmit(),
                decoration: const InputDecoration(
                  hintText: 'Ví dụ: Anh Khoa, CLB Q.11...',
                  hintStyle: AppTextStyles.searchHint,
                  filled: true,
                  fillColor: AppColors.inputFill,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.inputBorder,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: AppColors.textOnPrimary,
                    minimumSize: const Size(double.infinity, 46),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonBorder,
                    ),
                  ),
                  child: const Text('Xác nhận khóa giờ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectableOptionChip extends StatelessWidget {
  const _SelectableOptionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryDark : AppColors.inputFill,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.inputBorder,
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: isSelected
                ? AppTextStyles.chipActive
                : AppTextStyles.chipInactive,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
