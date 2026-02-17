import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:register_app/firebase_options.dart';
import 'package:register_app/login.dart';
import 'package:register_app/register.dart';
import 'package:register_app/welocme.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: "/register",
      routes: {
        "/register": (context) => const MyRegister(),
        "/login": (context) => const MyLogin(),
        "/home": (context) => const HomePage(),
      },
    );
  }
}

 