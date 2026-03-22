// import 'package:flutter/material.dart';

// class HistoryScreen extends StatelessWidget {
//   const HistoryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Trip History")),
//       body: ListView(
//         children: const [
//           ListTile(
//             leading: Icon(Icons.route),
//             title: Text("Trip - 12 Feb"),
//             subtitle: Text("Duration: 2h 10m"),
//             trailing: Text("High 🔴"),
//           ),
//           ListTile(
//             leading: Icon(Icons.route),
//             title: Text("Trip - 11 Feb"),
//             subtitle: Text("Duration: 45m"),
//             trailing: Text("Low 🟢"),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Trip History")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('trips')
            .where('userId', isEqualTo: user?.uid)
            .orderBy('startTime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var trips = snapshot.data!.docs;

          if (trips.isEmpty) {
            return const Center(child: Text("No trips yet"));
          }

          return ListView.builder(
            itemCount: trips.length,
            itemBuilder: (context, index) {
              var trip = trips[index];

              return ListTile(
                leading: const Icon(Icons.route),
                title: Text("Duration: ${trip['duration']} minutes"),
                subtitle: Text("Fatigue: ${trip['fatigueLevel']}"),
              );
            },
          );
        },
      ),
    );
  }
}
