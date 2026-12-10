import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:eventhub/core/widgets/spinkit_loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/features/staff/ticket_scanner/application/ticket_scanner/bloc/ticket_scanner_bloc.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/scanner/scanner_view_widget.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/scanner/scanner_controls_widget.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/scanner/scanner_status_indicator_widget.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/scanner/ticket_validation_dialogs.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';

class QRScannerView extends StatefulWidget {
  final String eventId;
  final String eventTitle;

  const QRScannerView({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<QRScannerView> createState() => _QRScannerViewState();
}

class _QRScannerViewState extends State<QRScannerView> {
  MobileScannerController? _controller;
  bool _isScanning = true;
  String? _staffId;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
    
    final userService = getIt<UserService>();
    final currentUser = userService.getCurrentUser()!; // Safe to use ! since auth is checked at splash
    _staffId = currentUser.uid;
    
    context.read<TicketScannerBloc>().add(const TicketScannerEvent.started());
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: BlocListener<TicketScannerBloc, TicketScannerState>(
        listener: (context, state) {
          if (state.isScanning) {
            _resumeScanning();
          } else if (state.isValidating) {
            _pauseScanning();
          } else if (state.isTicketValidated &&
              state.validationResult != null) {
            TicketValidationDialogs.showValidationResult(
              context,
              state.validationResult!,
              widget.eventId,
              _staffId!,
              _resetScanner,
            );
          } else if (state.isCheckInSuccessful && state.checkInResult != null) {
            TicketValidationDialogs.showCheckInSuccess(
              context,
              state.checkInResult!,
              _resetScanner,
            );
          } else if (state.isCheckInFailed && state.validationResult != null) {
            TicketValidationDialogs.showCheckInFailed(
              context,
              state.validationResult!,
              _resetScanner,
            );
          } else if (state.hasError && state.errorMessage.isNotEmpty) {
            TicketValidationDialogs.showError(
              context,
              state.errorMessage,
              _resetScanner,
            );
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_controller != null)
              BlocBuilder<TicketScannerBloc, TicketScannerState>(
                builder: (context, state) {
                  return ScannerViewWidget(
                    controller: _controller!,
                    onQRCodeDetected: _onQRCodeDetected,
                    isScanning: _isScanning,
                    statusIndicator: ScannerStatusIndicatorWidget(state: state),
                  );
                },
              )
            else
              const Center(child: SpinKitLoadingWidget(color: AppColors.white)),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: Row(
                  children: [
                    _CircleButton(icon: AppIcons.close, onTap: _goToDashboard),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Scan tickets',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppColors.white),
                          ),
                          Text(
                            widget.eventTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color:
                                      AppColors.white.withValues(alpha: 0.75),
                                ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    _CircleButton(
                      icon: AppIcons.lightning,
                      onTap: () => _controller?.toggleTorch(),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ScannerControlsWidget(
                onReset: _resetScanner,
                onGoToDashboard: _goToDashboard,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onQRCodeDetected(BarcodeCapture capture) {
    if (!_isScanning || _staffId == null) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final qrCode = barcodes.first.rawValue;
      if (qrCode != null) {
        context.read<TicketScannerBloc>().add(
          TicketScannerEvent.scanQRCode(
            qrCode: qrCode,
            eventId: widget.eventId,
            staffId: _staffId!,
          ),
        );
      }
    }
  }

  void _resetScanner() {
    setState(() {
      _isScanning = true;
    });
    context.read<TicketScannerBloc>().add(const TicketScannerEvent.resetScanner());
  }

  void _pauseScanning() {
    setState(() {
      _isScanning = false;
    });
  }

  void _resumeScanning() {
    setState(() {
      _isScanning = true;
    });
  }

  void _goToDashboard() {
    // Navigate back or to a placeholder dashboard
    context.pop();
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final Object icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: AppIcon(icon, size: 20.sp, color: AppColors.white),
        ),
      ),
    );
  }
}
