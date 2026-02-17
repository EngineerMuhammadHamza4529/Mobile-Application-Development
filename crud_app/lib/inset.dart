import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class InsertData extends StatefulWidget {
  const InsertData({super.key});

  @override
  State<InsertData> createState() => _InsertDataState();
}

class _InsertDataState extends State<InsertData> {
  TextEditingController name=TextEditingController();
  TextEditingController age=TextEditingController();
  TextEditingController email=TextEditingController();
  TextEditingController pass=TextEditingController();
  adddata(){
    FirebaseFirestore.instance.collection('users').add({
      "name":name.text,
      "age":age.text,
      "email":email.text,
      "password":pass.text
    }
  
    ).then((value)=>print("data $value.id")).catchError((error)=>print("Error data"));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextFormField(controller: name,),
          TextFormField(controller: age,),
          TextFormField(controller: email,),
          TextFormField(controller: pass,),
          ElevatedButton(onPressed: (){
            adddata();
            Navigator.pushNamed(context, "/readsdata");
          }, child: Text("Regsiter"))
        ],
      ),
    );
  }
}