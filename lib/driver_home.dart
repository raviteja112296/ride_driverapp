import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverHome extends StatefulWidget {
  const DriverHome({super.key});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  final Set<String> _seenRideIds = {};
  void showNewRideDialog(
  String rideId,
  String pickup,
  String drop,
) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text("🚕 New Ride Request"),
      content: Text(
        "Pickup: $pickup\nDrop: $drop",
        style: const TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Reject"),
        ),
        ElevatedButton(
          onPressed: () async {
            await FirebaseFirestore.instance
                .collection('rides')
                .doc(rideId)
                .update({
              'status': 'accepted',
              'driverId': 'DRIVER123',
            });

            Navigator.pop(context);
          },
          child: const Text("Accept Ride"),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Driver Home"),
      ),
      body: StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection('rides')
      .where('status', isEqualTo: 'requested')
      .snapshots(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return const Center(
        child: Text("No ride requests"),
      );
    }

    final rides = snapshot.data!.docs;

    return ListView.builder(
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];
        final rideId = ride.id;

if (!_seenRideIds.contains(rideId)) {
  _seenRideIds.add(rideId);

  // show dialog AFTER build completes
  WidgetsBinding.instance.addPostFrameCallback((_) {
    showNewRideDialog(
  rideId,
  ride['pickup'],
  ride['drop'],
);

  });
}

        return Card(
          margin: const EdgeInsets.all(10),
          child: ListTile(
            title: Text("Pickup: ${ride['pickup']}"),
            subtitle: Text("Drop: ${ride['drop']}"),
            trailing: ElevatedButton(
              onPressed: () {
                // Accept logic later
              },
              child: const Text("Accept"),
            ),
          ),
        );
      },
    );
  },
),

    );
  }
}
