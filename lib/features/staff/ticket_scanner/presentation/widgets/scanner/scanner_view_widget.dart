import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/scanner/scanner_overlay_widget.dart';

/// Full-bleed camera preview with the scan overlay on top. The status pill is
/// placed just under the scan window by the parent.
class ScannerViewWidget extends StatelessWidget {
  final MobileScannerController controller;
  final void Function(BarcodeCapture) onQRCodeDetected;
  final bool isScanning;
  final Widget statusIndicator;

  const ScannerViewWidget({
    super.key,
    required this.controller,
    required this.onQRCodeDetected,
    required this.isScanning,
    required this.statusIndicator,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final window = ScannerOverlayWidget.windowFor(constraints.biggest);

        return Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: controller,
              onDetect: onQRCodeDetected,
            ),
            ScannerOverlayWidget(isScanning: isScanning),
            Positioned(
              top: window.bottom + 20,
              left: 0,
              right: 0,
              child: Center(child: statusIndicator),
            ),
          ],
        );
      },
    );
  }
}
