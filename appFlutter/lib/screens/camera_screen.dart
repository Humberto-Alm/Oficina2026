import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:roadify_logger/controllers/camera_controller.dart';

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  final String saveDirectory;

  const CameraScreen({
    Key? key,
    required this.camera,
    required this.saveDirectory,
  }) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraControllerHandler _cameraHandler;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _cameraHandler = CameraControllerHandler(
      camera: widget.camera,
      saveDirectory: widget.saveDirectory,
    );

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    await _cameraHandler.initialize();
    if (!mounted) return;
    setState(() {
      _initialized = true;
    });
  }

  @override
  void dispose() {
    _cameraHandler.dispose();
    super.dispose();
  }

  Future<void> _handleTakePicture() async {
    final path = await _cameraHandler.takePicture();
    if (path != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Foto salva!")),
      );
    }
  }

  Future<void> _handleToggleRecording() async {
    final path = await _cameraHandler.toggleVideoRecording();
    if (mounted) {
      setState(() {});
      if (path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vídeo salvo!")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black, 
      body: Stack(
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _cameraHandler.controller.value.previewSize?.height ?? 0,
                height: _cameraHandler.controller.value.previewSize?.width ?? 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CameraPreview(_cameraHandler.controller),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 40,
            child: FloatingActionButton(
              heroTag: "photo",
              backgroundColor: Colors.white,
              onPressed: _handleTakePicture,
              child: const Icon(
                Icons.camera,
                color: Colors.black,
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            right: 40,
            child: FloatingActionButton(
              heroTag: "video",
              backgroundColor:
                  _cameraHandler.isRecording ? Colors.red :  Colors.white,
              onPressed: _handleToggleRecording,
              child: Icon(
                _cameraHandler.isRecording ? Icons.stop : Icons.videocam,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 