import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';

class RecordingService {
  CameraController? _controller;

  Future<void> startRecording() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    final camera = cameras.first;
    _controller = CameraController(camera, ResolutionPreset.medium);
    await _controller!.initialize();
    await _controller!.startVideoRecording();
  }

  Future<File?> stopRecordingAndGetFile() async {
    if (_controller == null) return null;
    final XFile xfile = await _controller!.stopVideoRecording();
    await _controller!.dispose();
    _controller = null;
    return File(xfile.path);
  }
}