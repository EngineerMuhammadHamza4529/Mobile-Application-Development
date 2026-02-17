import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mydatabase/update.dart';

class fetching extends StatefulWidget {
  @override
  State<fetching> createState() => _MyWidgetState();
}

class Students {
  String id;
  String name;
  String city;
  String age;
  Students(this.id, this.name, this.city, this.age);
}










































class _MyWidgetState extends State<fetching> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Fetching"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "All Students",
              style: TextStyle(fontSize: 20),
            ),
          ),
          Table(
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: Colors
                      .black, // Set the background color for the first row
                ),
                children: [
                  TableCell(
                    child: Container(
                      height: 50.0,
                      child: Center(
                        child:
                            Text('Name', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                  TableCell(
                    child: Container(
                      height: 50.0,
                      child: Center(
                        child:
                            Text('City', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                  TableCell(
                    child: Container(
                      height: 50.0,
                      child: Center(
                        child:
                            Text('Age', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                  TableCell(
                    child: Container(
                      height: 50.0,
                      child: Center(
                          child: Text("Edit",
                              style: TextStyle(color: Colors.white))),
                    ),
                  ),
                  TableCell(
                    child: Container(
                      height: 50.0,
                      child: Center(
                          child: Text("Delete",
                              style: TextStyle(color: Colors.white))),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Expanded(
            child: Container(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('Students')
                    .orderBy("St_name", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: Text("No Data found"));
                  }
                  var myydata = snapshot.data?.docs;
                  List<Students> mylist = [];
                  for (var x in myydata!) {
                    mylist.add(Students(
                        x.id, x['St_name'], x['St_city'], x['St_age']));
                  }
                  return ListView.builder(
                    itemCount: mylist.length,
                    itemBuilder: (context, index) {
                      return Table(
                        border: TableBorder.all(),
                        children: [
                          TableRow(
                            children: [
                              TableCell(
                                child: Container(
                                  height: 50.0,
                                  child: Center(
                                    child: Text(mylist[index].name),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Container(
                                  height: 50.0,
                                  child: Center(
                                    child: Text(mylist[index].city),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Container(
                                  height: 50.0,
                                  child: Center(
                                    child: Text(mylist[index].age),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: GestureDetector(
                                  onTap: () {
                                    update(mylist[index].id);
                                  },
                                  child: Container(
                                    height: 50.0,
                                    child: Center(
                                      child: Icon(Icons.edit),
                                    ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: GestureDetector(
                                  onTap: () {
                                    del(mylist[index].id);
                                  },
                                  child: Container(
                                    height: 50.0,
                                    child: Center(
                                      child: Icon(Icons.delete),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

//alert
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
          content: Text("data has been deleted!!"),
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

  void del(String documentId) async {
    try {
      await FirebaseFirestore.instance
          .collection('Students')
          .doc(documentId)
          .delete();
      alert();
    } catch (e) {
      print('Error deleting document: $e');
      // Handle the error, show an error message, etc.
    }
  }

  void update(String id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Edit(id)),
    );
  }
}
