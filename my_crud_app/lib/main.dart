import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_crud_app/firebase_options.dart';
import 'package:my_crud_app/insert.dart';
import 'package:my_crud_app/read.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Firestore CRUD",
      theme: ThemeData(
       
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // home: MyInsert() ,
      // home: MyRead(),
      initialRoute: '/insert',
      routes: {
        '/insert':(context)=>MyInsert(),
        '/read':(context)=>MyRead()
      },
    );
  }
}

