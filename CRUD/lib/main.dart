import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mydatabase/insert.dart';
import 'package:mydatabase/show.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: FirebaseOptions(
          apiKey: 'AIzaSyC3OAsFVRxuY88xpLmqXt-cG2J0wTV33b8',
          appId: '1:982845682539:android:7b755126415f4ab469d22e',
          messagingSenderId: '982845682539',
          projectId: 'flutterdb-2b587'));
  runApp(MaterialApp(
    home: fetching(),
  ));
}
