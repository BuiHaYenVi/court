import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class QrScannerViewfinder extends StatefulWidget {
  const QrScannerViewfinder({
    super.key,
    required this.isScanning,
    required this.isTorchOn,
    required this.onSimulateScanTap,
  });

  final bool isScanning;
  final bool isTorchOn;
  final VoidCallback onSimulateScanTap;

  @override
  State<QrScannerViewfinder> createState() => _QrScannerViewfinderState();
}

class _QrScannerViewfinderState extends State<QrScannerViewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanLineController;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      value: 0.5,
    );
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant QrScannerViewfinder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isScanning != widget.isScanning) {
      _syncAnimationState();
    }
  }

  void _syncAnimationState() {
    if (widget.isScanning) {
      _scanLineController.repeat(reverse: true);
    } else {
      _scanLineController.stop();
      _scanLineController.value = 0.5;
    }
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onSimulateScanTap,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double maxSide = constraints.maxHeight < 250 ? 156 : 204;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  color: AppColors.scannerBackground,
                  gradient: widget.isTorchOn
                      ? const RadialGradient(
                          center: Alignment.center,
                          radius: 0.85,
                          colors: <Color>[
                            AppColors.scannerTorchGlow,
                            AppColors.scannerBackground,
                          ],
                        )
                      : null,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: maxSide,
                        height: maxSide,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            const CustomPaint(
                              painter: _ScannerCornersPainter(),
                            ),
                            AnimatedBuilder(
                              animation: _scanLineController,
                              builder: (BuildContext context, Widget? child) {
                                final double topOffset = 18 +
                                    (_scanLineController.value *
                                        (maxSide - 38));
                                return Positioned(
                                  top: topOffset,
                                  left: 14,
                                  right: 14,
                                  child: child!,
                                );
                              },
                              child: Container(
                                height: 2.2,
                                decoration: const BoxDecoration(
                                  color: AppColors.scannerCorner,
                                  borderRadius: AppRadius.pillBorder,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Đưa mã QR trên điện thoại khách vào khung quét',
                        style: AppTextStyles.scannerGuide,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ScannerCornersPainter extends CustomPainter {
  const _ScannerCornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.scannerCorner
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double cornerLength = 30;
    const double radius = 14;
    final double w = size.width;
    final double h = size.height;

    final Path topLeft = Path()
      ..moveTo(0, cornerLength)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..lineTo(cornerLength, 0);

    final Path topRight = Path()
      ..moveTo(w - cornerLength, 0)
      ..lineTo(w - radius, 0)
      ..quadraticBezierTo(w, 0, w, radius)
      ..lineTo(w, cornerLength);

    final Path bottomLeft = Path()
      ..moveTo(0, h - cornerLength)
      ..lineTo(0, h - radius)
      ..quadraticBezierTo(0, h, radius, h)
      ..lineTo(cornerLength, h);

    final Path bottomRight = Path()
      ..moveTo(w - cornerLength, h)
      ..lineTo(w - radius, h)
      ..quadraticBezierTo(w, h, w, h - radius)
      ..lineTo(w, h - cornerLength);

    canvas.drawPath(topLeft, paint);
    canvas.drawPath(topRight, paint);
    canvas.drawPath(bottomLeft, paint);
    canvas.drawPath(bottomRight, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
