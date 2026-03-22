// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// ignore: unused_import
import 'fatigue_detection_screen.dart';
import '../widgets/custom_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Format seconds into HH:MM:SS
  String formatTime(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    return "${hours.toString().padLeft(2, '0')}:"
        "${minutes.toString().padLeft(2, '0')}:"
        "${secs.toString().padLeft(2, '0')}";
  }

  String getFatigueStatus(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;

    if (hours >= 2) {
      return "High 🔴";
    } else if (hours >= 1) {
      return "Medium 🟡";
    } else {
      return "Low 🟢";
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("DriveSafe Dashboard"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('trips')
            .where('userId', isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          int totalSeconds = 0;
          int tripsToday = 0;

          DateTime now = DateTime.now();
          DateTime startOfDay = DateTime(now.year, now.month, now.day);

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              final data = doc.data() as Map<String, dynamic>;

              DateTime startTime = (data['startTime'] as Timestamp).toDate();

              if (startTime.isAfter(startOfDay)) {
                int duration = (data['duration'] as num?)?.toInt() ?? 0;

                totalSeconds += duration;
                tripsToday++;
              }
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              /// USER CARD
              Card(
                elevation: 4,
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text("Current User"),
                  subtitle: Text(user?.email ?? "Unknown"),
                ),
              ),

              const SizedBox(height: 10),

              /// TODAY'S DRIVING TIME
              Card(
                elevation: 4,
                child: ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text("Today's Driving Time"),
                  subtitle: Text(formatTime(totalSeconds)),
                ),
              ),

              const SizedBox(height: 10),

              /// TRIPS TODAY
              Card(
                elevation: 4,
                child: ListTile(
                  leading: const Icon(Icons.route),
                  title: const Text("Trips Today"),
                  subtitle: Text("$tripsToday trips"),
                ),
              ),

              const SizedBox(height: 10),

              /// FATIGUE STATUS
              Card(
                elevation: 4,
                child: ListTile(
                  leading: const Icon(Icons.health_and_safety),
                  title: const Text("Fatigue Status"),
                  subtitle: Text(getFatigueStatus(totalSeconds)),
                ),
              ),
              const SizedBox(height: 25),

              /// START DRIVE
              CustomButton(
                text: "START DRIVE",
                onPressed: () {
                  Navigator.pushNamed(context, '/drive');
                  // Navigator.pushNamed(context, '/fatigue');
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => const FatigueDetectionScreen(),
                  //   ),
                  // );
                },
              ),

              const SizedBox(height: 10),

              /// TRIP HISTORY
              CustomButton(
                text: "Trip History",
                onPressed: () {
                  Navigator.pushNamed(context, '/history');
                },
              ),

              const SizedBox(height: 10),

              /// PROFILE
              CustomButton(
                text: "Profile",
                onPressed: () {
                  Navigator.pushNamed(context, '/profile');
                },
              ),

              const SizedBox(height: 10),

              /// LOGOUT
              CustomButton(
                text: "Logout",
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();

                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
