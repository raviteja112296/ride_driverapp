import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'driver_home.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const DriverApp());
}

class DriverApp extends StatefulWidget {
  const DriverApp({super.key});

  @override
  State<DriverApp> createState() => _DriverAppState();
}

class _DriverAppState extends State<DriverApp> {
  
  

  Future<void> saveDriverToken() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Ask permission (important for Android 13+)
  await messaging.requestPermission();

  String? token = await messaging.getToken();

  if (token != null) {
    await FirebaseFirestore.instance
        .collection('drivers')
        .doc('DRIVER123') // temporary hardcoded
        .set({
      'fcmToken': token,
      'isOnline': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print("FCM Token saved: $token");
  }
}
@override
void initState() {
  super.initState();
  saveDriverToken();
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Driver App',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const DriverHome(),
    );
  }
}
