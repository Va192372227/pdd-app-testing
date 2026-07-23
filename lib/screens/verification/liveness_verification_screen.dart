import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:provider/provider.dart';
import 'package:secure_voting_system/state/app_state.dart';
import 'package:secure_voting_system/services/firestore_service.dart';
import 'package:secure_voting_system/screens/voting/voting_screen.dart';
import 'package:crypto/crypto.dart';

class LivenessVerificationScreen extends StatefulWidget {
  const LivenessVerificationScreen({Key? key}) : super(key: key);

  @override
  State<LivenessVerificationScreen> createState() => _LivenessVerificationScreenState();
}

class _LivenessVerificationScreenState extends State<LivenessVerificationScreen> {
  CameraController? _cameraController;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true, // required for eye open probabilities
      enableTracking: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );
  
  bool _isProcessing = false;
  bool _isVerified = false;
  String _statusText = "Initializing camera...";
  String _challenge = "Please blink to verify liveness";
  
  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }
  
  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _statusText = "No cameras available.";
        });
        return;
      }
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front, 
        orElse: () => cameras.first
      );
      
      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      
      await _cameraController!.initialize();
      if (!mounted) return;
      
      setState(() {
        _statusText = "Looking for face...";
      });
      
      _cameraController!.startImageStream((CameraImage image) {
        if (!_isProcessing && !_isVerified) {
          _processCameraImage(image);
        }
      });
    } catch (e) {
      setState(() {
        _statusText = "Camera error (Use DEV Simulate Button)";
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    _isProcessing = true;
    try {
      if (kIsWeb) {
        // ML Kit does not support web directly, use simulate button
        _isProcessing = false;
        return;
      }

      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();
      
      final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());
      final imageRotation = InputImageRotationValue.fromRawValue(_cameraController!.description.sensorOrientation) ?? InputImageRotation.rotation0deg;
      final inputImageFormat = InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.nv21;
      
      final inputImageData = InputImageMetadata(
        size: imageSize,
        rotation: imageRotation,
        format: inputImageFormat,
        bytesPerRow: image.planes[0].bytesPerRow,
      );
      
      final inputImage = InputImage.fromBytes(bytes: bytes, metadata: inputImageData);
      
      final faces = await _faceDetector.processImage(inputImage);
      
      if (faces.isNotEmpty) {
        final face = faces.first;
        if (mounted) {
          setState(() {
            _statusText = "Face detected.";
          });
        }
        
        // Simple liveness: detect blink
        if (face.leftEyeOpenProbability != null && face.rightEyeOpenProbability != null) {
          if (face.leftEyeOpenProbability! < 0.3 && face.rightEyeOpenProbability! < 0.3) {
             _verifySuccess();
             return;
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _statusText = "No face detected. Please look at the camera.";
          });
        }
      }
    } catch (e) {
      // Fallback
    } finally {
      _isProcessing = false;
    }
  }

  void _verifySuccess() {
    if (_isVerified) return;
    _isVerified = true;
    setState(() {
      _statusText = "Liveness verified! Generating token...";
    });
    
    // Generate token
    final appState = Provider.of<AppState>(context, listen: false);
    final uid = appState.user?.uid ?? 'guest';
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final bytes = utf8.encode(uid + timestamp + "secure_voting_liveness");
    final digest = sha256.convert(bytes);
    final voteToken = digest.toString();
    
    // Audit Log
    FirestoreService.instance.addAuditLog('liveness_verification', {
      'uid': uid,
      'token_issued': voteToken,
    });
    
    // Navigate to voting
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => VotingScreen(voteToken: voteToken),
          )
        );
      }
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Identity Verification")),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue, width: 4),
              ),
              child: (_cameraController != null && _cameraController!.value.isInitialized)
                  ? CameraPreview(_cameraController!)
                  : const Center(child: CircularProgressIndicator()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Text(
                  _challenge,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  _statusText,
                  style: TextStyle(
                    fontSize: 16, 
                    color: _isVerified ? Colors.blue : Colors.grey
                  ),
                ),
                const SizedBox(height: 24),
                // Fallback button for emulators or web where camera/ML Kit might fail
                ElevatedButton(
                  onPressed: _verifySuccess,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange, // distinctive color for dev bypass
                  ),
                  child: const Text("Simulate Verification (Dev Bypass)"),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
