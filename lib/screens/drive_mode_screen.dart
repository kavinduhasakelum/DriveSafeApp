// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriveModeScreen extends StatefulWidget {
  const DriveModeScreen({super.key});

  @override
  State<DriveModeScreen> createState() => _DriveModeScreenState();
}

class _DriveModeScreenState extends State<DriveModeScreen> {
  /// CAMERA
  CameraController? cameraController;
  late FaceDetector faceDetector;

  FlutterTts flutterTts = FlutterTts();

  bool isProcessing = false;
  int closedEyeFrames = 0;

  /// MAP
  GoogleMapController? mapController;
  Marker? driverMarker;

  List<LatLng> routePoints = [];
  Polyline routePolyline = const Polyline(
    polylineId: PolylineId("route"),
    points: [],
    width: 5,
    color: Colors.blue,
  );

  /// GPS
  StreamSubscription<Position>? positionStream;
  Position? lastPosition;

  double speed = 0;
  double distance = 0;

  /// TIMER
  Timer? timer;
  int seconds = 0;

  /// FATIGUE
  String fatigueLevel = "Low 🟢";

  DateTime? startTime;

  @override
  void initState() {
    super.initState();

    startTime = DateTime.now();

    initCamera();
    startTracking();
    startTimer();

    faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        performanceMode: FaceDetectorMode.accurate,
      ),
    );
  }

  /// CAMERA INIT
  Future<void> initCamera() async {
    final cameras = await availableCameras();

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    cameraController = CameraController(
      frontCamera,
      ResolutionPreset.low,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await cameraController!.initialize();

    cameraController!.startImageStream(processCameraImage);

    setState(() {});
  }

  /// FATIGUE DETECTION
  Future<void> processCameraImage(CameraImage image) async {
    if (isProcessing) return;
    isProcessing = true;

    try {
      final WriteBuffer buffer = WriteBuffer();

      for (Plane plane in image.planes) {
        buffer.putUint8List(plane.bytes);
      }

      final bytes = buffer.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes.first.bytesPerRow,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      if (faces.isNotEmpty) {
        final face = faces.first;

        double? leftEye = face.leftEyeOpenProbability;
        double? rightEye = face.rightEyeOpenProbability;

        if (leftEye != null && rightEye != null) {
          if (leftEye < 0.4 && rightEye < 0.4) {
            closedEyeFrames++;

            if (closedEyeFrames > 8) {
              fatigueLevel = "High 🔴";

              speakAlert();

              closedEyeFrames = 0;
            }
          } else {
            closedEyeFrames = 0;
          }
        }
      }
    } catch (e) {
      print(e);
    }

    isProcessing = false;
  }

  /// VOICE ALERT
  Future<void> speakAlert() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);

    await flutterTts.speak(
      "Driver wake up. You appear tired. Please take a break.",
    );
  }

  /// GPS TRACKING
  void startTracking() {
    LocationSettings settings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 3,
    );

    positionStream = Geolocator.getPositionStream(locationSettings: settings)
        .listen((Position position) {
          LatLng current = LatLng(position.latitude, position.longitude);

          /// driver marker
          driverMarker = Marker(
            markerId: const MarkerId("driver"),
            position: current,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
          );

          /// add route point
          routePoints.add(current);

          /// polyline update
          routePolyline = Polyline(
            polylineId: const PolylineId("route"),
            points: routePoints,
            width: 5,
            color: Colors.blue,
          );

          /// speed
          speed = position.speed * 3.6;

          /// distance
          if (lastPosition != null) {
            distance += Geolocator.distanceBetween(
              lastPosition!.latitude,
              lastPosition!.longitude,
              position.latitude,
              position.longitude,
            );
          }

          lastPosition = position;

          /// camera follow
          mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: current, zoom: 17),
            ),
          );

          setState(() {});
        });
  }

  /// TIMER
  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      seconds++;

      setState(() {});
    });
  }

  /// FORMAT TIME
  String formatTime() {
    int h = seconds ~/ 3600;
    int m = (seconds % 3600) ~/ 60;
    int s = seconds % 60;

    return "$h:$m:$s";
  }

  /// STOP DRIVE
  Future<void> stopDrive() async {
    timer?.cancel();
    positionStream?.cancel();

    DateTime endTime = DateTime.now();

    await FirebaseFirestore.instance.collection("trips").add({
      "userId": FirebaseAuth.instance.currentUser!.uid,
      "startTime": startTime,
      "endTime": endTime,
      "duration": seconds,
      "distance": distance,
      "speed": speed,
      "fatigue": fatigueLevel,

      "route": routePoints
          .map((p) => {"lat": p.latitude, "lng": p.longitude})
          .toList(),
    });

    Navigator.pop(context);
  }

  @override
  void dispose() {
    timer?.cancel();
    positionStream?.cancel();
    cameraController?.dispose();
    faceDetector.close();
    flutterTts.stop();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("DriveSafe")),

      body: Column(
        children: [
          /// CAMERA
          SizedBox(
            height: 200,
            child: cameraController == null
                ? const Center(child: CircularProgressIndicator())
                : CameraPreview(cameraController!),
          ),

          /// DASHBOARD
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Icon(Icons.speed),
                    Text("${speed.toStringAsFixed(1)} km/h"),
                  ],
                ),

                Column(
                  children: [
                    const Icon(Icons.health_and_safety),
                    Text(fatigueLevel),
                  ],
                ),

                Column(children: [const Icon(Icons.timer), Text(formatTime())]),

                Column(
                  children: [
                    const Icon(Icons.route),
                    Text("${(distance / 1000).toStringAsFixed(2)} km"),
                  ],
                ),
              ],
            ),
          ),

          /// MAP
          Expanded(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(6.9271, 79.8612),
                zoom: 14,
              ),

              myLocationEnabled: true,
              myLocationButtonEnabled: true,

              markers: {if (driverMarker != null) driverMarker!},

              polylines: {routePolyline},

              onMapCreated: (controller) {
                mapController = controller;
              },
            ),
          ),

          /// STOP BUTTON
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 60),
              ),
              onPressed: stopDrive,
              child: const Text("STOP DRIVE", style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}
