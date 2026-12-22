import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../features/payments/payments.dart';
import '../../providers/auth_provider.dart';
import 'plant.dart';
import 'plant_details_screen.dart';
import 'plant_service.dart';

/// Takes a photo and asks the AI which plant it is.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  late final AppLifecycleListener _lifecycle;
  CameraController? _camera;
  String? _error;
  bool _isScanning = false;
  bool _isFlashOn = false;

  @override
  void initState() {
    super.initState();
    // Other apps can't use the camera until we let go of it.
    _lifecycle = AppLifecycleListener(onPause: _stop, onRestart: _start);
    _start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('This device has no camera.');
        return;
      }
      final camera = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.high,
        enableAudio: false,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return;
      }
      setState(() {
        _camera = camera;
        _error = null;
      });
    } on CameraException catch (error) {
      _showError(
        error.code.startsWith('CameraAccess')
            ? 'Allow the camera in the settings of your phone.'
            : 'The camera could not start.',
      );
    }
  }

  void _stop() {
    final camera = _camera;
    if (camera == null) return;
    setState(() {
      _camera = null;
      _isFlashOn = false;
    });
    camera.dispose();
  }

  Future<void> _toggleFlash() async {
    try {
      await _camera!.setFlashMode(_isFlashOn ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _isFlashOn = !_isFlashOn);
    } on CameraException catch (error) {
      debugPrint('$error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This camera has no flash.')),
      );
    }
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to scan a plant'),
        content: const Text(
          '1. Hold the phone so the plant fills the picture.\n'
          '2. Make sure there is enough light.\n'
          '3. Take a photo and wait for the answer.\n'
          '4. Add the plant to your garden if you want to keep it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (mounted) setState(() => _error = message);
  }

  Future<void> _scan() async {
    setState(() => _isScanning = true);
    try {
      await runWithPaywall(
        context,
        ref,
        usageKey: 'scan_plant',
        freeLimit: 3,
        action: _identify,
      );
    } catch (error) {
      debugPrint('$error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is NoPlantFound
                ? 'There is no plant in the photo.'
                : 'That did not work. Try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _identify() async {
    final photo = await (await _camera!.takePicture()).readAsBytes();
    final plants = ref.read(plantServiceProvider);
    final PlantInfo info = await plants.identify(photo);
    // An error, so a scan nobody saw doesn't count as one of the free ones.
    if (!mounted) throw StateError('The camera was closed.');

    final uid = ref.read(authProvider).value!.uid;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantDetailsScreen(
          info: info,
          photo: MemoryImage(photo),
          buttonLabel: 'Add to my garden',
          onPressed: () => plants.save(uid, info, photo),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan a plant'),
        actions: [
          if (camera != null)
            IconButton(
              onPressed: _toggleFlash,
              tooltip: _isFlashOn ? 'Turn off the flash' : 'Turn on the flash',
              icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off),
            ),
          IconButton(
            onPressed: _showHelp,
            tooltip: 'Help',
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: Center(
        child: camera == null
            ? Padding(
                padding: const EdgeInsets.all(AppConfig.spacingL),
                child: _error == null
                    ? const CircularProgressIndicator()
                    : Text(_error!, textAlign: TextAlign.center),
              )
            : CameraPreview(camera),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: camera == null
          ? null
          : FloatingActionButton.large(
              onPressed: _isScanning ? null : _scan,
              tooltip: 'Take a photo',
              child: _isScanning
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.camera_alt),
            ),
    );
  }
}
