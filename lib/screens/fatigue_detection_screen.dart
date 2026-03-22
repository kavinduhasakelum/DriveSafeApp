// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/services.dart' show WriteBuffer;
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
// import 'package:flutter_tts/flutter_tts.dart';

// class FatigueDetectionScreen extends StatefulWidget {
//   const FatigueDetectionScreen({super.key});

//   @override
//   State<FatigueDetectionScreen> createState() => _FatigueDetectionScreenState();
// }

// class _FatigueDetectionScreenState extends State<FatigueDetectionScreen> {
//   CameraController? cameraController;
//   late FaceDetector faceDetector;
//   FlutterTts flutterTts = FlutterTts();

//   bool isProcessing = false;
//   bool alertShowing = false;

//   int closedEyeFrames = 0;
//   int faceCount = 0;

//   @override
//   void initState() {
//     super.initState();

//     faceDetector = FaceDetector(
//       options: FaceDetectorOptions(
//         enableClassification: true,
//         enableLandmarks: true,
//         performanceMode: FaceDetectorMode.accurate,
//       ),
//     );

//     initCamera();
//   }

//   Future<void> initCamera() async {
//     final cameras = await availableCameras();

//     final frontCamera = cameras.firstWhere(
//       (camera) => camera.lensDirection == CameraLensDirection.front,
//     );

//     cameraController = CameraController(
//       frontCamera,
//       ResolutionPreset.medium,
//       enableAudio: false,
//       imageFormatGroup: ImageFormatGroup.nv21,
//     );

//     await cameraController!.initialize();

//     cameraController!.startImageStream(processCameraImage);

//     setState(() {});
//   }

//   Future<void> processCameraImage(CameraImage image) async {
//     if (isProcessing) return;
//     isProcessing = true;

//     try {
//       final WriteBuffer allBytes = WriteBuffer();

//       for (Plane plane in image.planes) {
//         allBytes.putUint8List(plane.bytes);
//       }

//       final bytes = allBytes.done().buffer.asUint8List();

//       final imageSize = Size(image.width.toDouble(), image.height.toDouble());

//       final rotation =
//           InputImageRotationValue.fromRawValue(
//             cameraController!.description.sensorOrientation,
//           ) ??
//           InputImageRotation.rotation0deg;

//       final inputImage = InputImage.fromBytes(
//         bytes: bytes,
//         metadata: InputImageMetadata(
//           size: imageSize,
//           rotation: rotation,
//           format: InputImageFormat.nv21,
//           bytesPerRow: image.planes.first.bytesPerRow,
//         ),
//       );

//       final faces = await faceDetector.processImage(inputImage);

//       setState(() {
//         faceCount = faces.length;
//       });

//       print("Faces detected: ${faces.length}");

//       if (faces.isNotEmpty) {
//         final face = faces.first;

//         double? leftEye = face.leftEyeOpenProbability;
//         double? rightEye = face.rightEyeOpenProbability;

//         print("Left Eye: $leftEye");
//         print("Right Eye: $rightEye");

//         if (leftEye != null && rightEye != null) {
//           if (leftEye < 0.4 && rightEye < 0.4) {
//             closedEyeFrames++;

//             if (closedEyeFrames > 8) {
//               showFatigueAlert();
//               speakAlert();

//               closedEyeFrames = 0;
//             }
//           } else {
//             closedEyeFrames = 0;
//           }
//         }
//       }
//     } catch (e) {
//       print("Detection error: $e");
//     }

//     isProcessing = false;
//   }

//   Future<void> speakAlert() async {
//     await flutterTts.setLanguage("en-US");
//     await flutterTts.setPitch(1.0);
//     await flutterTts.setSpeechRate(0.5);

//     await flutterTts.speak(
//       "Driver wake up. You appear tired. Please take a break.",
//     );
//   }

//   void showFatigueAlert() {
//     if (alertShowing) return;

//     alertShowing = true;

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Fatigue Alert"),
//         content: const Text("Driver appears tired. Please take a break."),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               alertShowing = false;
//             },
//             child: const Text("OK"),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     cameraController?.dispose();
//     faceDetector.close();
//     flutterTts.stop();

//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (cameraController == null || !cameraController!.value.isInitialized) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       appBar: AppBar(title: const Text("Fatigue Detection")),
//       body: Stack(
//         children: [
//           CameraPreview(cameraController!),

//           Positioned(
//             bottom: 30,
//             left: 20,
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               color: Colors.black54,
//               child: Text(
//                 "Faces detected: $faceCount",
//                 style: const TextStyle(
//                   color: Colors.red,
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
