import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MyUpdate extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> userData;

  MyUpdate({required this.docId, required this.userData});

  @override
  State<MyUpdate> createState() => _MyUpdateState();
}

class _MyUpdateState extends State<MyUpdate> {
  late TextEditingController name;
  late TextEditingController age;
  late TextEditingController email;
  late TextEditingController pass;


  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.userData['name']);
    age = TextEditingController(text: widget.userData['age']);
    email = TextEditingController(text: widget.userData['email']);
    pass = TextEditingController(text: widget.userData['password']);
  }


  updateData() async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(widget.docId)
        .update({
      "name": name.text,
      "age": age.text,
      "email": email.text,
      "password": pass.text,
    }).then((value) => print("Data Updated"))
      .catchError((error) => print("Error: $error"));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Update Data")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: "Name", border: OutlineInputBorder()),
            ),
            SizedBox(height: 10),
            TextField(
              controller: age,
              decoration: InputDecoration(labelText: "Age", border: OutlineInputBorder()),
            ),
            SizedBox(height: 10),
            TextField(
              controller: email,
              decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder()),
            ),
            SizedBox(height: 10),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder()),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await updateData();
                Navigator.pop(context); // wapas list pe
              },
              child: Text("Update"),
            )
          ],
        ),
      ),
    );
  }
}
