import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_crud_app/update.dart';


class MyRead extends StatefulWidget {
  const MyRead({super.key});

  @override
  State<MyRead> createState() => _MyReadState();
}

class _MyReadState extends State<MyRead> {
  Future<void> deleteUser(String docId) async {
    await FirebaseFirestore.instance.collection("users").doc(docId).delete();
  }

  bool isImage(String filename) {
    final ext = filename.toLowerCase();
    return ext.endsWith('.png') || ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.gif');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Users Data")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("users").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error loading data"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          var data = snapshot.data!.docs;

          if (data.isEmpty) {
            return Center(child: Text("No users found"));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var user = data[index].data() as Map<String, dynamic>;

              final filename = user['filename'];
              final fileBytesList = user['filebyte'] != null ? List<int>.from(user['filebyte']) : null;

              return Card(
                margin: EdgeInsets.all(12),
                child: ListTile(
                  contentPadding: EdgeInsets.all(12),
                  leading: CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user['name'] ?? "No Name"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Email: ${user['email'] ?? 'N/A'}"),
                      Text("Age: ${user['age'] ?? 'N/A'}"),
                      SizedBox(height: 8),
                      if (filename != null) ...[
                        Text("File: $filename", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        if (fileBytesList != null && isImage(filename))
                          Image.memory(
                            Uint8List.fromList(fileBytesList),
                            height: 100,
                            width: 100,
                            fit: BoxFit.cover,
                          )
                        else
                          Row(
                            children: [
                              Icon(Icons.insert_drive_file, color: Colors.grey),
                              SizedBox(width: 8),
                              Expanded(child: Text(filename)),
                            ],
                          ),
                      ]
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyUpdate(
                                docId: data[index].id,
                                userData: user,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await deleteUser(data[index].id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("User Deleted")),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}