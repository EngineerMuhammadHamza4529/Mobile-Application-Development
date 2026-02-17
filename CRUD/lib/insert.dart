import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class Insertion extends StatefulWidget {
  @override
  State<Insertion> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Insertion> {
  TextEditingController usController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController ageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("insertion")),
      body: Column(children: [
        TextField(
          decoration: InputDecoration(hintText: "Your name"),
          controller: usController,
        ),
        TextField(
          decoration: InputDecoration(hintText: "Your city"),
          controller: cityController,
        ),
        TextField(
          decoration: InputDecoration(hintText: "Your age"),
          controller: ageController,
        ),
        ElevatedButton(
            onPressed: () {
              add();
            },
            child: Text("Insert"))
      ]),
    );
  }

  Future<void> add() async {
    FirebaseFirestore db = FirebaseFirestore.instance;
    CollectionReference tab = db.collection("Students");
    Map<String, dynamic> data = {
      "St_name": usController.text,
      "St_city": cityController.text,
      "St_age": ageController.text
    };
    try {
      await tab.add(data);
      alert();
      usController.text = "";
      cityController.text = "";
      ageController.text = "";
    } catch (e) {
      print('$e');
    }
  }

  void alert() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.blue[50],
          title: Row(
            children: [
              Icon(Icons.check, color: Colors.green),
              Text("Success!"),
            ],
          ),
          content: Text("data has been iserted!"),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text("OK"))
          ],
        );
      },
    );
  }
}
