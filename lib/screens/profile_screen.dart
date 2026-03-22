// import 'package:flutter/material.dart';

// class ProfileScreen extends StatelessWidget {
//   const ProfileScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Driver Profile")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: const [
//             CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
//             SizedBox(height: 20),
//             Text("User123", style: TextStyle(fontSize: 22)),
//             SizedBox(height: 10),
//             ListTile(
//               leading: Icon(Icons.directions_car),
//               title: Text("Vehicle Type"),
//               subtitle: Text("Car"),
//             ),
//             ListTile(
//               leading: Icon(Icons.notifications),
//               title: Text("Break Reminder"),
//               subtitle: Text("Enabled"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ProfileScreen extends StatelessWidget {
//   const ProfileScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Driver Profile"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () {
//               // Refresh data
//               setState(() {});
//             },
//           ),
//         ],
//       ),
//       body: StreamBuilder<DocumentSnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('users')
//             .doc(user?.uid)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || !snapshot.data!.exists) {
//             return const Center(child: Text('User data not found'));
//           }

//           var userData = snapshot.data!.data() as Map<String, dynamic>;

//           return Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 CircleAvatar(
//                   radius: 40,
//                   child: Text(
//                     user?.email?[0].toUpperCase() ?? 'U',
//                     style: const TextStyle(fontSize: 30),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Text(
//                   user?.email ?? 'No email',
//                   style: const TextStyle(fontSize: 18),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   'Member since: ${_formatDate(user?.metadata.creationTime)}',
//                   style: const TextStyle(color: Colors.grey),
//                 ),
//                 const SizedBox(height: 30),
//                 ListTile(
//                   leading: const Icon(Icons.directions_car),
//                   title: const Text("Vehicle Type"),
//                   subtitle: Text(userData['vehicleType'] ?? 'Car'),
//                   trailing: IconButton(
//                     icon: const Icon(Icons.edit),
//                     onPressed: () => _editVehicleType(context, userData),
//                   ),
//                 ),
//                 ListTile(
//                   leading: const Icon(Icons.notifications),
//                   title: const Text("Break Reminder"),
//                   subtitle: Text(
//                     userData['breakReminder'] == true ? 'Enabled' : 'Disabled',
//                   ),
//                   trailing: Switch(
//                     value: userData['breakReminder'] ?? true,
//                     onChanged: (value) async {
//                       await FirebaseFirestore.instance
//                           .collection('users')
//                           .doc(user?.uid)
//                           .update({'breakReminder': value});
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   String _formatDate(DateTime? date) {
//     if (date == null) return 'Unknown';
//     return '${date.day}/${date.month}/${date.year}';
//   }

//   void _editVehicleType(BuildContext context, Map<String, dynamic> userData) {
//     final controller = TextEditingController(text: userData['vehicleType']);

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Edit Vehicle Type'),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(
//             hintText: 'Enter vehicle type',
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               final user = FirebaseAuth.instance.currentUser;
//               await FirebaseFirestore.instance
//                   .collection('users')
//                   .doc(user?.uid)
//                   .update({'vehicleType': controller.text});
//               if (context.mounted) Navigator.pop(context);
//             },
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("No user logged in")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Driver Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {}); // Now this works correctly
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("User data not found"));
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  child: Text(
                    user.email != null ? user.email![0].toUpperCase() : "U",
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  user.email ?? "No email",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 10),
                Text(
                  "Member since: ${_formatDate(user.metadata.creationTime)}",
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                /// Vehicle Type
                ListTile(
                  leading: const Icon(Icons.directions_car),
                  title: const Text("Vehicle Type"),
                  subtitle: Text(userData['vehicleType'] ?? 'Car'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editVehicleType(context, userData),
                  ),
                ),

                /// Break Reminder
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text("Break Reminder"),
                  subtitle: Text(
                    userData['breakReminder'] == true ? "Enabled" : "Disabled",
                  ),
                  trailing: Switch(
                    value: userData['breakReminder'] ?? true,
                    onChanged: (value) async {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .update({'breakReminder': value});
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Unknown";
    return "${date.day}/${date.month}/${date.year}";
  }

  void _editVehicleType(BuildContext context, Map<String, dynamic> userData) {
    final controller = TextEditingController(text: userData['vehicleType']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Vehicle Type"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter vehicle type"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .update({'vehicleType': controller.text});
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
