import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    cameras = await availableCameras();
  } catch (e) {
    cameras = [];
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CameraPage(),
    );
  }
}

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? controller;
  XFile? image;
  bool isCameraReady = false;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    if (cameras.isEmpty) {
      print("Tidak ada kamera tersedia");
      return;
    }

    controller = CameraController(
      cameras[0],
      ResolutionPreset.medium,
    );

    try {
      await controller!.initialize();
      setState(() {
        isCameraReady = true;
      });
    } catch (e) {
      print("Camera error: $e");
    }
  }

  Future<void> takePicture() async {
    if (controller == null || !controller!.value.isInitialized) return;

    try {
      final img = await controller!.takePicture();
      setState(() {
        image = img;
      });
    } catch (e) {
      print("Capture error: $e");
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isCameraReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Camera App"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: CameraPreview(controller!),
          ),

          const SizedBox(height: 10),

          ElevatedButton.icon(
            onPressed: takePicture,
            icon: const Icon(Icons.camera_alt),
            label: const Text("Ambil Foto"),
          ),

          const SizedBox(height: 10),

          if (image != null)
            const Text(
              "Gambar berhasil diambil",
              style: TextStyle(fontSize: 16),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}