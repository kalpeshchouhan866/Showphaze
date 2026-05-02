import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/scan_qr/controller/scan_qr_controller.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  _QRScannerScreenState createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  MobileScannerController cameraController = MobileScannerController(
      formats: [BarcodeFormat.qrCode],
      detectionSpeed: DetectionSpeed.noDuplicates);
  String? scannedData;
  late AnimationController _animationController;
  final ScanQrController scanQrController = Get.put(ScanQrController());

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    cameraController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // void _onQRViewCreated(QRViewController controller) {
  //   this.cameraController = controller;

  //   controller.scannedDataStream.listen((scanData) {
  //     if (!mounted || scanData.code == null) return;

  //     setState(() {
  //       scannedData = scanData.code;
  //     });

  //     print('Scanned QR Code: $scannedData');

  //     controller.pauseCamera(); // Pause scanning to prevent multiple detections
  //     showScannerDetailDialog(scannedData);
  //   });
  // }

  Widget _buildScannerOverlay() {
    return Stack(
      children: [
        Positioned.fill(
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.5),
              BlendMode.srcOut,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.transparent,
                backgroundBlendMode: BlendMode.dstOut,
              ),
            ),
          ),
        ),
        Center(
          child: Container(
            height: 250,
            width: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _ScannerOverlayPainter(_animationController),
          ),
        ),
        const Positioned(
          bottom: 50,
          left: 0,
          right: 0,
          child: Text(
            "Align QR code within the frame to scan",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (BarcodeCapture capture) {
              final barcode = capture.barcodes.first;
              final image = capture.image; // Inspect captured frame
              debugPrint(
                  'Barcode formats: ${capture.barcodes.map((b) => b.format)}');
              if (barcode.rawValue == null) return;
              setState(() {
                scannedData = barcode.rawValue;
              });
              Navigator.pop(context);
              Get.toNamed(Routes.scanQrDetailScreen,
                  arguments: {'qrData': scannedData});
              // scanQrController.decodeQrData(scannedData ?? "");
              cameraController.stop();
            },
          ),
          _buildScannerOverlay(),
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.flash_on, color: Colors.white),
              onPressed: () => cameraController.toggleTorch(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final Animation<double> animation;

  _ScannerOverlayPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final scannerRect = Rect.fromCenter(
      center: center,
      width: 250,
      height: 250,
    );

    // Draw moving line
    final linePaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2;

    final linePosition =
        scannerRect.top + (animation.value * scannerRect.height);
    canvas.drawLine(
      Offset(scannerRect.left, linePosition),
      Offset(scannerRect.right, linePosition),
      linePaint,
    );

    // Draw corner borders
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    const cornerLength = 30.0;

    // Top left
    canvas.drawPath(
      Path()
        ..moveTo(scannerRect.left, scannerRect.top + cornerLength)
        ..lineTo(scannerRect.left, scannerRect.top)
        ..lineTo(scannerRect.left + cornerLength, scannerRect.top),
      borderPaint,
    );

    // Top right
    canvas.drawPath(
      Path()
        ..moveTo(scannerRect.right - cornerLength, scannerRect.top)
        ..lineTo(scannerRect.right, scannerRect.top)
        ..lineTo(scannerRect.right, scannerRect.top + cornerLength),
      borderPaint,
    );

    // Bottom left
    canvas.drawPath(
      Path()
        ..moveTo(scannerRect.left, scannerRect.bottom - cornerLength)
        ..lineTo(scannerRect.left, scannerRect.bottom)
        ..lineTo(scannerRect.left + cornerLength, scannerRect.bottom),
      borderPaint,
    );

    // Bottom right
    canvas.drawPath(
      Path()
        ..moveTo(scannerRect.right - cornerLength, scannerRect.bottom)
        ..lineTo(scannerRect.right, scannerRect.bottom)
        ..lineTo(scannerRect.right, scannerRect.bottom - cornerLength),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
