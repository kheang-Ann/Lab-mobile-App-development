// lib/screens/capture_screen.dart
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/geo_photo.dart';

/// Exercise 5 helper: captures a photo + GPS location and saves to Hive
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? _controller;
  bool _initializing = true;
  bool _saving = false;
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
      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _initializing = false;
      });
    }
  }

  Future<void> _captureAndSave() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() => _saving = true);

    try {
      // 1. Get location
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services disabled');

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // 2. Take picture
      final xFile = await _controller!.takePicture();

      // 3. Copy to documents directory
      final docsDir = await getApplicationDocumentsDirectory();
      final fileName = 'geo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = p.join(docsDir.path, fileName);
      await File(xFile.path).copy(savedPath);

      // 4. Save to Hive
      final box = Hive.box<GeoPhoto>('photos');
      await box.add(GeoPhoto(
        imagePath: savedPath,
        latitude: position.latitude,
        longitude: position.longitude,
        capturedAt: DateTime.now(),
      ));

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Capture'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_initializing) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }
    if (_error != null) {
      return Center(
        child: Text('Camera error:\n$_error',
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center),
      );
    }
    return Column(
      children: [
        Expanded(child: CameraPreview(_controller!)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: _saving
              ? const CircularProgressIndicator(color: Colors.white)
              : GestureDetector(
                  onTap: _captureAndSave,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      color: Colors.white24,
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 36),
                  ),
                ),
        ),
      ],
    );
  }
}
