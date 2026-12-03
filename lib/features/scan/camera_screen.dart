import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _flashOn = false;
  bool _isTaking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller =
          CameraController(back, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Kamera tidak dapat dibuka. Periksa izin kamera.');
      }
    }
  }

  Future<void> _toggleFlash() async {
    final c = _controller;
    if (c == null) return;
    final next = !_flashOn;
    await c.setFlashMode(next ? FlashMode.torch : FlashMode.off);
    setState(() => _flashOn = next);
  }

  Future<void> _takePicture() async {
    final c = _controller;
    if (c == null || _isTaking) return;
    setState(() => _isTaking = true);
    try {
      final file = await c.takePicture();
      if (!mounted) return;
      Navigator.pop(context, file);
    } catch (_) {
      if (mounted) setState(() => _isTaking = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              )
            : (c == null || !c.value.isInitialized)
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(child: CameraPreview(c)),

                      Positioned(
                        top: 12,
                        left: 12,
                        right: 12,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton.filled(
                              onPressed: () => Navigator.pop(context),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                                minimumSize: const Size(56, 56),
                              ),
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.white, size: 28),
                            ),
                            IconButton.filled(
                              onPressed: _toggleFlash,
                              tooltip: _flashOn ? 'Matikan flash' : 'Nyalakan flash',
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    _flashOn ? AppColors.accent : Colors.black54,
                                minimumSize: const Size(56, 56),
                              ),
                              icon: Icon(
                                _flashOn
                                    ? Icons.flash_on_rounded
                                    : Icons.flash_off_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Positioned(
                        bottom: 32,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: GestureDetector(
                            onTap: _takePicture,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                    color: AppColors.primary, width: 5),
                              ),
                              child: _isTaking
                                  ? const Padding(
                                      padding: EdgeInsets.all(22),
                                      child: CircularProgressIndicator(
                                          strokeWidth: 3),
                                    )
                                  : null,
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