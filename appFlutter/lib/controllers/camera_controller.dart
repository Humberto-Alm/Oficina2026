import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path/path.dart' as path;

class CameraControllerHandler {
  final CameraDescription camera;
  final String saveDirectory;

  late CameraController controller;
  bool isRecording = false;

  CameraControllerHandler({
    required this.camera,
    required this.saveDirectory,
  });

  Future<void> initialize() async {
    controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: true,
    );
    await controller.initialize();
  }

  void dispose() {
    controller.dispose();
  }

  Future<String?> takePicture() async {
    try {
      final image = await controller.takePicture();
      final fileName = 'IMG_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = path.join(saveDirectory, fileName);
      await File(image.path).copy(filePath);
      return filePath;
    } catch (e) {
      print("Erro ao tirar foto: $e");
      return null;
    }
  }

  Future<String?> toggleVideoRecording() async {
    try {
      if (isRecording) {
        final file = await controller.stopVideoRecording();
        final fileName = 'VID_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final filePath = path.join(saveDirectory, fileName);
        await File(file.path).copy(filePath);
        isRecording = false;
        return filePath;
      } else {
        await controller.startVideoRecording();
        isRecording = true;
        return null;
      }
    } catch (e) {
      print("Erro ao gravar vídeo: $e");
      return null;
    }
  }
}
