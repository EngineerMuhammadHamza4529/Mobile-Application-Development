import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Edit extends StatefulWidget {
  String myid;
  Edit(this.myid);

  @override
  State<Edit> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Edit> {
  TextEditingController usename = TextEditingController();
  TextEditingController age = TextEditingController();
  TextEditingController city = TextEditingController();

  void initState() {
    fetchData();
  }

  Future<void> fetchData() async {
    DocumentSnapshot data = await FirebaseFirestore.instance
        .collection("Students")
        .doc(widget.myid)
        .get();

    if (data.exists) {
      usename.text = data.get("St_name");
      age.text = data.get("St_age");
      city.text = data.get("St_city");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("abc"),
      ),
      body: Center(
          child: Column(
        children: [
          TextField(
            decoration: InputDecoration(hintText: "enter your name"),
            controller: usename,
          ),
          SizedBox(height: 20),
          TextField(
            decoration: InputDecoration(hintText: "enter your age"),
            controller: age,
          ),
          SizedBox(height: 20),
          TextField(
            decoration: InputDecoration(hintText: "enter your city"),
            controller: city,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            child: Text("click"),
            onPressed: () {
              update();
            },
          ),
        ],
      )),
    );
  }

  void update() {
    FirebaseFirestore.instance.collection('Students').doc(widget.myid).update(
        {'St_name': usename.text, 'St_age': age.text, 'St_city': city.text});
    Navigator.of(context).pop();
  }
}
