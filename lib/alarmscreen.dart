import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:just_audio/just_audio.dart';

class AlarmOn extends StatefulWidget {
  const AlarmOn({super.key});

  @override
  State<AlarmOn> createState() => _AlarmOnState();
}

class _AlarmOnState extends State<AlarmOn> {
  final DatabaseReference _alarmRef = FirebaseDatabase.instance.ref(
    "Commands/alarm",
  );
  late AudioPlayer _player;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();

    // Comment out autoplay for now so we can test manually
    _playAlarm();
  }

  Future<void> _playAlarm() async {
    try {
      await _player.setAsset('assets/audio/507491_107780-lq.mp3');
      _player.setLoopMode(LoopMode.one);
      _player.play();
    } catch (e) {
      print("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade900,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              "ALARM!",
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              "Duck, cover, and hold!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () async {
                await _alarmRef.set(false);
                await _player.stop();

                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text(
                "Dismiss",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
