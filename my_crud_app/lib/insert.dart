import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class MyInsert extends StatefulWidget {
  const MyInsert({super.key});

  @override
  State<MyInsert> createState() => _MyInsertState();
}

class _MyInsertState extends State<MyInsert> {
  String? filename;
  Uint8List? filebyte;
  TextEditingController name = TextEditingController();
  TextEditingController age = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController pass = TextEditingController();


  Future<void> addImage() async{
    FilePickerResult? res = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true
    );

    if(res!=null)
    {
      setState(() {
        filename = res.files.first.name;
        filebyte = res.files.first.bytes;
      });
    }
  }


  addData() async {
    await FirebaseFirestore.instance.collection('users').add({
      "name": name.text,
      "age": age.text,
      "email": email.text,
      "password": pass.text,
      "filename": filename,
      "filebyte": filebyte?.toList()
    }).then((value) => print("Data Added: ${value.id}"))
      .catchError((error) => print("Error: $error"));
  }

  @override
@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Insert Data")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: age,
              decoration: const InputDecoration(
                labelText: "Age",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: email,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Upload file button
            ElevatedButton(
              onPressed: addImage,
              child: const Text("Pick File"),
            ),

            const SizedBox(height: 10),
            Text(filename ?? "No file selected"),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await addData();
                Navigator.pushNamed(context, '/read');
              },
              child: const Text("Insert"),
            ),
          ],
        ),
      ),
    );
  }
}
