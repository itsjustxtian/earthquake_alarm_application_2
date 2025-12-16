import 'package:earthquake_alarm_application_2/linechart.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'alarmscreen.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ensure the initialization is done before running the app
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase initialized successfully!");
  } catch (e) {
    print("Error initializing Firebase: $e");
    // You might want to show a critical error screen here
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Connection Checker',
      home: Scaffold(
        backgroundColor: Color(0xFF0D1321),
        appBar: AppBar(
          toolbarHeight: 75,
          title: Center(
            child: Text(
              'Earthquake Alarm System',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          backgroundColor: Color(0xFF1D2D44),
        ),
        body: ConnectionChecker(),
      ),
    );
  }
}

class ConnectionChecker extends StatefulWidget {
  const ConnectionChecker({super.key});

  @override
  State<ConnectionChecker> createState() => _ConnectionCheckerState();
}

class _ConnectionCheckerState extends State<ConnectionChecker> {
  @override
  void initState() {
    super.initState();
  }

  Widget _buildRtdbStatus(AsyncSnapshot<DatabaseEvent> snapshot) {
    String rtdbStatus = 'Connecting...';
    Color statusColor = Color(0xFF0D1321);
    Icon messageIcon = Icon(LucideIcons.rotateCw, color: statusColor);

    if (snapshot.hasError) {
      rtdbStatus = 'Disconnected.';
      statusColor = Colors.red.shade700;
      messageIcon = Icon(LucideIcons.circleAlert, color: statusColor);
    } else if (snapshot.connectionState == ConnectionState.waiting) {
      rtdbStatus = 'Connecting...';
      statusColor = Colors.orange.shade700;
      messageIcon = Icon(LucideIcons.rotateCw, color: statusColor);
    } else if (snapshot.hasData) {
      // The DatabaseEvent contains a DataSnapshot
      final DataSnapshot dataSnapshot = snapshot.data!.snapshot;

      if (dataSnapshot.exists) {
        // Access is successful and data exists.
        //final value = dataSnapshot.value;
        rtdbStatus = 'Connected';
        statusColor = Colors.green.shade700;
        messageIcon = Icon(Icons.check_box, color: statusColor);
      } else {
        // Access is successful, but the path does not contain data.
        rtdbStatus = 'No data.';
        statusColor = Colors.orange.shade700;
      }
    }

    return Row(
      children: [
        messageIcon,
        SizedBox(width: 4),
        Text(
          rtdbStatus,
          style: TextStyle(
            fontSize: 16,
            color: statusColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 6.0,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30), // pill corners
            ),
            child: Row(
              children: [
                Text(
                  "Connection status: ",
                  style: TextStyle(color: Color(0xFF0D1321)),
                ),
                StreamBuilder<DatabaseEvent>(
                  stream: FirebaseDatabase.instance
                      .ref("Commands/alarm")
                      .onValue,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final dataSnapshot = snapshot.data!.snapshot;
                      final value = dataSnapshot.value;

                      // Check if alarm is true
                      if (value == true) {
                        // Navigate to AlarmScreen if not already there
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AlarmOn()),
                          );
                        });
                      }
                    }

                    // Still show the status row
                    return _buildRtdbStatus(snapshot);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24.0),
          Text(
            "Live Chart",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          SizedBox(height: 8.0),
          Text(
            "Live feed from the ESP32 sensor.",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.normal,
              fontSize: 16,
            ),
          ),
          LineChartSample10(),
          SizedBox(height: 12.0),
          Text(
            "History",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          SizedBox(height: 8.0),
          Text(
            "You can view the history of detected earthquakes here.",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.normal,
              fontSize: 16,
            ),
          ),
          Card(
            elevation: 4,
            color: Color(0xFF1D2D44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              height: 250,
              padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 6.0),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('logs') // your Firestore collection
                    .orderBy('starttimestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text("Error loading data");
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];

                      final duration = doc['duration']; // e.g. "5 mins"
                      final startTimestamp = doc['starttimestamp'];
                      final endTimestamp = doc['endtimestamp'];

                      // Convert Firestore Timestamp to DateTime
                      final startDateTime = (startTimestamp as Timestamp)
                          .toDate();
                      final endDateTime = (endTimestamp as Timestamp).toDate();

                      // Format date and time
                      final dateStr = DateFormat(
                        'MMMM d, yyyy',
                      ).format(startDateTime);
                      final timeRange =
                          "${DateFormat('hh:mm a').format(startDateTime)} - ${DateFormat('hh:mm a').format(endDateTime)}";

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(dateStr),
                          subtitle: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(timeRange),
                              Text("Duration: $duration"),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
