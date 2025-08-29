import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cams = await availableCameras();
  final cam = cams.first; // Use the first available camera
  runApp(MyApp(cameraDescription: cam));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.cameraDescription});
  final CameraDescription cameraDescription;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MRE: enableAudio=false crash (iOS)',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: RecordPage(cameraDescription: cameraDescription),
    );
  }
}

class RecordPage extends StatefulWidget {
  const RecordPage({super.key, required this.cameraDescription});
  final CameraDescription cameraDescription;

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  late final CameraController _controller;
  bool _initializing = true;
  bool _recording = false;
  String? _lastVideoPath;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.cameraDescription,
      ResolutionPreset.medium,
      // *** Key for repro: audio explicitly disabled ***
      enableAudio: false,
    );
    _init();
  }

  Future<void> _init() async {
    try {
      await _controller.initialize();

      setState(() => _initializing = false);
    } catch (e) {
      setState(() {
        _initializing = false;
        _error = 'Initialization error: $e';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    setState(() => _error = null);
    try {
      if (!_recording) {
        await _controller
            .startVideoRecording(); // no path; plugin returns XFile on stop
        setState(() => _recording = true);
      } else {
        final file = await _controller.stopVideoRecording();
        setState(() {
          _recording = false;
          _lastVideoPath = file.path;
        });
      }
    } catch (e) {
      setState(() => _error = 'Record error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('MRE: enableAudio=false crash (iOS)')),
        body: Center(child: Text(_error!, textAlign: TextAlign.center)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('MRE: enableAudio=false crash (iOS)')),
      body: Column(
        children: [
          Expanded(
            child:
                _controller.value.isInitialized
                    ? CameraPreview(_controller)
                    : const Center(child: Text('Camera not initialized')),
          ),
          if (_lastVideoPath != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Last video: $_lastVideoPath'),
            ),
          const SizedBox(height: 12),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleRecord,
        label: Text(_recording ? 'Stop' : 'Record'),
        icon: Icon(_recording ? Icons.stop : Icons.fiber_manual_record),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
