import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ReadData extends StatefulWidget {
  const ReadData({super.key});

  @override
  State<ReadData> createState() => _ReadDataState();
}

class _ReadDataState extends State<ReadData> {
  deletedata(String docid) async {
    await FirebaseFirestore.instance.collection("users").doc(docid).delete();
  }

  update(String docid, String name, String age, String email, String password)async{
    await FirebaseFirestore.instance.collection("users").doc(docid).update({
      "name":name,
      "age":age,
      "email":email,
      "password":password
    });
  }

  void editdata(BuildContext context, String docid, Map<String, dynamic>user){
    TextEditingController name=TextEditingController(text: user["name"]);
    TextEditingController age=TextEditingController(text: user["age"]);
    TextEditingController email=TextEditingController(text: user["email"]);
    TextEditingController pass=TextEditingController(text: user["password"]);

    showDialog(
      context: context, 
      builder: (context){
      return AlertDialog(
        title: Text("user form"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(controller: name,),
              TextFormField(controller: age,),
              TextFormField(controller: email,),
              TextFormField(controller: pass,),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: ()async{
              await update(
                docid,
                name.text,
                age.text,
                email.text,
                pass.text,
              );
              Navigator.pop(context);
            }, 
            child: Text("Save")),

            ElevatedButton(onPressed: (){Navigator.pop(context);}, child: Text("Cancel"))
        ],
      );
      }
      );
  }

  // void editdialog(BuildContext context, String docid, Map<String, dynamic> user){
  //  TextEditingController name=TextEditingController(text: user["name"]);
  //  TextEditingController age=TextEditingController(text: user["age"]);
  //    TextEditingController email=TextEditingController(text: user["email"]);
  //    TextEditingController pass=TextEditingController(text: user["pass"]);

  //   showDialog(
  //     context: context, 
  //     builder: (context){
  //       return AlertDialog(
  //         title: Text("Edit User Form"),
  //         content: SingleChildScrollView(
  //           child: Column(
  //             children: [
  //               TextFormField(controller: name,),
  //               TextFormField(controller: age,),
  //               TextFormField(controller: email,),
  //               TextFormField(controller: pass,),
  //             ],
  //           ),
  //         ),
  //         actions: [
  //           ElevatedButton(
  //             onPressed: (){
  //                updatedata(
  //                   docid,
  //                   name.text,
  //                   age.text,
  //                   email.text,
  //                   pass.text,
  //                 );
  //                 Navigator.pop(context);

                  
  //             }, 
  //             child: Text("save")),
  //             ElevatedButton(onPressed: (){
  //               Navigator.pop(context);
  //             }, child: Text("Cancel"))
  //         ],
  //       );
  //     }
  //     );
  // }

  // void showEditDialog(BuildContext context, String docid, Map<String, dynamic> user) {
  //   TextEditingController nameController = TextEditingController(text: user["name"]);
  //   TextEditingController ageController = TextEditingController(text: user["age"]);
  //   TextEditingController emailController = TextEditingController(text: user["email"]);
  //   TextEditingController passController = TextEditingController(text: user["password"]);

  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: Text("Edit User"),
  //         content: SingleChildScrollView(
  //           child: Column(
  //             children: [
  //               TextField(
  //                 controller: nameController,
  //                 decoration: InputDecoration(labelText: "Name"),
  //               ),
  //               TextField(
  //                 controller: ageController,
  //                 decoration: InputDecoration(labelText: "Age"),
  //               ),
  //               TextField(
  //                 controller: emailController,
  //                 decoration: InputDecoration(labelText: "Email"),
  //               ),
  //               TextField(
  //                 controller: passController,
  //                 decoration: InputDecoration(labelText: "Password"),
  //               ),
  //             ],
  //           ),
  //         ),
  //         actions: [
  //           ElevatedButton(
  //             onPressed: () async {
  //               await updatedata(
  //                 docid,
  //                 nameController.text,
  //                 ageController.text,
  //                 emailController.text,
  //                 passController.text,
  //               );
  //               Navigator.pop(context); // dialog close
  //             },
  //             child: Text("Save"),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //             },
  //             child: Text("Cancel"),
  //           )
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("users").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text("Data not found");
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          var data = snapshot.data!.docs;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var user = data[index].data() as Map<String, dynamic>;
              var ids = data[index].id;

              return ListTile(
                leading: Text(user["name"]),
                title: Text(user["age"]),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user["email"]),
                    Text(user["password"]),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            await deletedata(ids);
                          },
                          child: Text("Delete"),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            editdata(context, ids, user);
                          },
                          child: Text("Edit"),
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}







































// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class ReadData extends StatefulWidget {
//   const ReadData({super.key});

//   @override
//   State<ReadData> createState() => _ReadDataState();
// }

// class _ReadDataState extends State<ReadData> {

//   deletedata(String docid)async{
//     await FirebaseFirestore.instance.collection("users").doc(docid).delete();
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection("users").snapshots(), 
//         builder: (context, snapshot){
//           if(snapshot.hasError){
//             return Text("Data not found");
//           }

//           if(snapshot.connectionState==ConnectionState.waiting){
//             return CircularProgressIndicator();
//           }

//           var data=snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: data.length,
//             itemBuilder: (context,index){
//               var user=data[index].data() as Map<String, dynamic>;
//               var ids=data[index].id;

//               return ListTile(
//                 leading: Text(user["name"]),
//                 title: Text(user["age"]),
//                 subtitle: Column(
//                   children: [
//                     Text(user["email"]),
//                     Text(user["password"]),
//                     ElevatedButton(onPressed: ()async{
//                       await deletedata(ids);
//                     }, child: Text("Delete")),

//                     ElevatedButton(onPressed: (){}, 
//                     child: Text("edit")),
//                   ],
//                 ),
//               );
//             }
//             );
//         }
         
//         ),
//     );
//   }
// }

































// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class ReadData extends StatefulWidget {
//   const ReadData({super.key});

//   @override
//   State<ReadData> createState() => _ReadDataState();
// }

// class _ReadDataState extends State<ReadData> {
//   deletedata(String docid) async {
//     await FirebaseFirestore.instance.collection("users").doc(docid).delete();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('users').snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.hasError) {
//             return Text("Data Not Fetch");
//           }
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Center(child: CircularProgressIndicator());
//           }

//           var data = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: data.length,
//             itemBuilder: (context, index) {
//               var users = data[index].data() as Map<String, dynamic>;
//               var docId = data[index].id; // <-- Document ID yahan se aayega

//               return Card(
//                 child: ListTile(
//                   leading: Text(users["name"] ?? "no name"),
//                   title: Text(users["age"] ?? "no age"),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(users["email"] ?? ""),
//                       Text(users["password"] ?? ""),
//                       ElevatedButton(
//                         onPressed: () async {
//                           await deletedata(docId); // <-- yeh pass karo
//                         },
//                         child: Text("Delete"),
//                       )
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
