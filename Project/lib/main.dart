import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:work/Splash.dart';
import 'package:work/firebase_options.dart';
import 'package:get/get.dart';

class myapp extends StatefulWidget {
  const myapp({super.key});

  @override
  State<myapp> createState() => _myappState();
}

class _myappState extends State<myapp> {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: Splash(),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Call after Firebase is initialized

  runApp(myapp());
}
