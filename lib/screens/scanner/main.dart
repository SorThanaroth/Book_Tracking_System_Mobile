import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

enum ScanType {
  book,
  table,
}

class ScannerScreen extends StatefulWidget {
  final ScanType scanType;

  const ScannerScreen({
    super.key,
    this.scanType = ScanType.book,
  });

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with WidgetsBindingObserver {
  MobileScannerController? cameraController;
  bool _isScanned = false;
  bool _isTorchOn = false;
  bool _hasPermission = false;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (cameraController == null) return;

    switch (state) {
      case AppLifecycleState.resumed:
        _initializeCamera();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        cameraController?.stop();
        break;
    }
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _isInitializing = true;
    });

    // Check permission
    final status = await Permission.camera.status;

    if (status.isDenied) {
      final result = await Permission.camera.request();
      if (!result.isGranted) {
        setState(() {
          _hasPermission = false;
          _isInitializing = false;
        });
        return;
      }
    }

    if (status.isPermanentlyDenied) {
      setState(() {
        _hasPermission = false;
        _isInitializing = false;
      });
      return;
    }

    setState(() {
      _hasPermission = true;
    });

    // Initialize camera controller
    try {
      cameraController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
        torchEnabled: false,
      );

      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        _isInitializing = false;
      });
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      setState(() {
        _isInitializing = false;
        _hasPermission = false;
      });
    }
  }

  void _toggleTorch() {
    if (cameraController == null) return;
    cameraController!.toggleTorch();
    setState(() {
      _isTorchOn = !_isTorchOn;
    });
  }

  String get _title {
    return widget.scanType == ScanType.book
        ? 'Scan Book Barcode'
        : 'Scan Table QR Code';
  }

  String get _instruction {
    return widget.scanType == ScanType.book
        ? 'Position the book barcode within the frame'
        : 'Position the table QR code within the frame';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          if (_hasPermission && cameraController != null)
            IconButton(
              onPressed: _toggleTorch,
              icon: Icon(
                _isTorchOn ? Icons.flash_on : Icons.flash_off,
                color: _isTorchOn ? Colors.yellow : Colors.grey,
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isInitializing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing camera...'),
          ],
        ),
      );
    }

    if (!_hasPermission) {
      return _buildPermissionDenied();
    }

    if (cameraController == null) {
      return const Center(
        child: Text('Camera not available'),
      );
    }

    return Stack(
      children: [
        MobileScanner(
          controller: cameraController!,
          onDetect: (BarcodeCapture capture) {
            if (_isScanned) return;

            final barcode = capture.barcodes.first;
            final String? code = barcode.rawValue;

            if (code != null) {
              setState(() {
                _isScanned = true;
              });
              cameraController?.stop();
              Navigator.pop(context, code);
            }
          },
        ),
        _buildOverlay(),
        _buildInstructions(),
      ],
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            const Text(
              'Camera Permission Required',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Please grant camera permission to scan barcodes and QR codes',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                final status = await Permission.camera.request();
                if (status.isGranted) {
                  _initializeCamera();
                } else if (status.isPermanentlyDenied) {
                  openAppSettings();
                }
              },
              icon: const Icon(Icons.settings),
              label: const Text('Grant Permission'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6AB7FB),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(
            color: widget.scanType == ScanType.book
                ? const Color(0xFF6AB7FB)
                : const Color(0xFF4CAF50),
            width: 3,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            // Corner decorations
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                    left: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                    right: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                    left: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
                    ),
                    right: BorderSide(
                      color: widget.scanType == ScanType.book
                          ? const Color(0xFF6AB7FB)
                          : const Color(0xFF4CAF50),
                      width: 4,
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

  Widget _buildInstructions() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.scanType == ScanType.book
                  ? Icons.barcode_reader
                  : Icons.qr_code_scanner,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              _instruction,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}