import 'dart:async';
import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

/// Live preview that periodically takes a high-resolution frame for card OCR.
class LiveCardCameraScreen extends StatefulWidget {
  const LiveCardCameraScreen({super.key, required this.onFrame});
  final Future<bool> Function(String path) onFrame;

  @override
  State<LiveCardCameraScreen> createState() => _LiveCardCameraScreenState();
}

class _LiveCardCameraScreenState extends State<LiveCardCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _initializing = false;
  Timer? _timer;
  bool _capturing = false;
  bool _hasAttemptedScan = false;
  bool _torchEnabled = false;
  // Preserve the user's selected focus point across automatic captures.
  Offset _focusPoint = const Offset(0.5, 0.5);
  String _status = 'Camera voorbereiden…';
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_controller == null && !_initializing) _initialize();
      return;
    }

    // Release the camera while the app is backgrounded or interrupted.
    _timer?.cancel();
    _timer = null;
    final controller = _controller;
    _controller = null;
    if (mounted) {
      setState(() => _status = 'Camera gepauzeerd. Hervatten…');
    }
    if (controller != null) unawaited(controller.dispose());
  }

  Future<void> _initialize() async {
    if (_initializing || !mounted) return;
    _initializing = true;
    CameraController? pendingController;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw Exception('Geen camera gevonden.');
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        // Fine card text and set numbers need more pixels than a standard preview.
        // The camera plugin falls back to the closest supported device size.
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      pendingController = controller;
      await controller.initialize();
      // Focus and exposure on the center of the guide, where the card should be.
      await controller.setFocusMode(FocusMode.auto);
      await controller.setExposureMode(ExposureMode.auto);
      try {
        await controller.setFocusPoint(_focusPoint);
        await controller.setExposurePoint(_focusPoint);
      } catch (_) {
        // Some camera devices do not support manual focus/exposure points.
      }
      // Keep the torch off by default: direct flash often creates glare on
      // glossy and holographic cards. The user can enable it when needed.
      const torchEnabled = false;
      final lifecycleState = WidgetsBinding.instance.lifecycleState;
      if (!mounted ||
          (lifecycleState != null && lifecycleState != AppLifecycleState.resumed)) {
        return; // The finally block disposes the pending controller.
      }
      pendingController = null;
      _controller = controller;
      _torchEnabled = torchEnabled;
      _error = null;
      setState(() => _status =
          'Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.');
      _timer = Timer.periodic(const Duration(milliseconds: 3200), (_) => _captureAndScan());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      await pendingController?.dispose();
      _initializing = false;
      // A quick background/foreground transition can finish initialization
      // after the resume event. Retry once the in-flight attempt has settled.
      if (mounted &&
          _controller == null &&
          _error == null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _initialize();
      }
    }
  }

  Future<void> _retryCamera() async {
    if (_initializing || !mounted) return;
    setState(() {
      _error = null;
      _status = 'Camera opnieuw voorbereiden…';
    });
    await _initialize();
  }

  Future<void> _focusAt(Offset position, Size size) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized ||
        size.width <= 0 || size.height <= 0) return;
    final point = Offset(
      (position.dx / size.width).clamp(0.0, 1.0),
      (position.dy / size.height).clamp(0.0, 1.0),
    );
    _focusPoint = point;
    try {
      await controller.setFocusMode(FocusMode.auto);
      await controller.setExposureMode(ExposureMode.auto);
      await controller.setFocusPoint(_focusPoint);
      await controller.setExposurePoint(_focusPoint);
      if (mounted) setState(() => _status =
          'Scherpstelling aangepast. Houd de kaart even stil.');
    } catch (_) {
      if (mounted) setState(() =>
          _status = 'Tik om scherp te stellen wordt niet ondersteund door deze camera.');
    }
  }

  Future<void> _toggleTorch() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final enable = !_torchEnabled;
      await controller.setFlashMode(enable ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() {
        _torchEnabled = enable;
        _status = enable
            ? 'Zaklamp aan. Richt de kaart in het kader.'
            : 'Zaklamp uit. Richt de kaart in het kader.';
      });
    } catch (_) {
      if (mounted) setState(() => _status = 'Zaklamp wordt niet ondersteund door deze camera.');
    }
  }

  Future<void> _captureAndScan() async {
    final controller = _controller;
    if (_capturing || controller == null || !controller.value.isInitialized) return;
    _capturing = true;
    try {
      // Re-trigger autofocus immediately before each still capture. The live
      // preview can shift focus when a glossy card is moved into the guide.
      try {
        await controller.setFocusMode(FocusMode.auto);
        await controller.setFocusPoint(_focusPoint);
      } catch (_) {
        // Keep scanning on devices that do not expose focus-point controls.
      }
      await Future<void>.delayed(const Duration(milliseconds: 450));
      final photo = await controller.takePicture();
      if (!mounted) return;
      setState(() => _status = 'Kaart wordt automatisch herkend…');
      final found = await widget.onFrame(photo.path);
      if (!mounted) return;
      _hasAttemptedScan = true;
      if (found) {
        _timer?.cancel();
        Navigator.of(context).pop(true);
      } else {
        setState(() => _status = 'Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.');
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Scannen opnieuw proberen…');
    } finally {
      _capturing = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Live kaartscanner'),
      ),
      body: _error != null
          ? Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Camera niet beschikbaar: $_error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _initializing ? null : _retryCamera,
                    icon: const Icon(Icons.refresh),
                    label: const Text('OPNIEUW PROBEREN'),
                  ),
                ],
              ),
            ))
          : controller == null || !controller.value.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) => _focusAt(
                          details.localPosition,
                          Size(constraints.maxWidth, constraints.maxHeight),
                        ),
                        child: CameraPreview(controller),
                      ),
                    ),
                    // The visual guide must not intercept taps: users should
                    // be able to tap the card area itself to set focus.
                    IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 270,
                          height: 380,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFFFD83D), width: 3),
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18, right: 18, bottom: 28,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .78),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_status,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _capturing ? null : _toggleTorch,
                                    icon: Icon(_torchEnabled ? Icons.flashlight_off : Icons.flashlight_on),
                                    label: Text(_torchEnabled ? 'LICHT UIT' : 'LICHT AAN'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: _capturing ? null : _captureAndScan,
                                    icon: const Icon(Icons.center_focus_strong),
                                    label: const Text('SCAN NU'),
                                  ),
                                ),
                              ],
                            ),
                            if (_hasAttemptedScan) ...[
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton.icon(
                                  onPressed: _capturing
                                      ? null
                                      : () {
                                          _timer?.cancel();
                                          Navigator.of(context).pop(false);
                                        },
                                  icon: const Icon(Icons.view_list_rounded),
                                  label: const Text('BEKIJK HERKENDE SUGGESTIES'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFF42C7FF),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
