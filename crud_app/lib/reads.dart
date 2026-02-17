

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ReadDatas extends StatefulWidget {
  const ReadDatas({super.key});

  @override
  State<ReadDatas> createState() => _ReadDatasState();
}

class _ReadDatasState extends State<ReadDatas> {

  deletedata(String docid)async{
    await FirebaseFirestore.instance.collection("users").doc(docid).delete();
  }

  //update code

  updatedata(String docid, String name, String age, String email, String password)async{
    await FirebaseFirestore.instance.collection("users").doc(docid).update({
      "name":name,
      "age":age,
      "email":email,
      "password":password
    }
    );
  }

  //edit work
  editdata(BuildContext context, String docid, Map<String,dynamic> user){
      TextEditingController name=TextEditingController(text: user["name"]);
      TextEditingController age=TextEditingController(text: user["age"]);
      TextEditingController email=TextEditingController(text: user["email"]);
      TextEditingController pass=TextEditingController(text: user["password"]);

      return showDialog(
        context: context, 
        builder: (context){
          return AlertDialog(
            title: Text("User Edit Form"),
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
                  onPressed: () async{
                    await updatedata(
                      docid,
                      name.text,
                      age.text,
                      email.text,
                      pass.text
                    );
                    Navigator.pop(context);
                  }, 
                  child: Text("save")),
              ElevatedButton(
                onPressed: (){
                  Navigator.pop(context);
                }, 
                child: Text("Cancel")),

              
            ],
          );
        }
        );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("users").snapshots(), 
      builder: (context,snapshot){
        if(snapshot.hasError){
          return Text("NO Data");
        }

        if(snapshot.connectionState==ConnectionState.waiting){
          return CircularProgressIndicator();
        }

        var data=snapshot.data!.docs;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context,index){
            var user=data[index].data() as Map<String,dynamic>;
            var ids=data[index].id;

            return ListTile(
              leading: Text(user["name"]),
              title: Text(user["age"]),
              subtitle: Column(
                children: [
                  Text(user["email"]),
                  Text(user["password"]),
                  SizedBox(height: 20,),

                  ElevatedButton(
                    onPressed: ()async{
                      await deletedata(ids);
                    }, 
                    child: Text("Delete"),
                    ),
                    SizedBox(height: 20,),
                    ElevatedButton(
                      onPressed: (){
                        editdata(context, ids, user);
                      }, 
                      child: Text("Edit")),
                ],
              ),
            );
          }
          );
      }
      ),
    );
  }
}
































// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class ReadDatas extends StatefulWidget {
//   const ReadDatas({super.key});

//   @override
//   State<ReadDatas> createState() => _ReadDataState();
// }

// class _ReadDataState extends State<ReadDatas> {

//   deletedata(String docid)async{
//     await FirebaseFirestore.instance.collection("users").doc(docid).delete();
//   }

//   update(String docid, String name, String age, String email, String password)async{
//     await FirebaseFirestore.instance.collection("users").doc(docid).update({
//       "name":name,
//       "age":age,
//       "email":email,
//       "password":password
//     });
//   }

//   editdata(BuildContext context, String docid, Map<String, dynamic>user){
//     TextEditingController name=TextEditingController(text: user["name"]);
//     TextEditingController age=TextEditingController(text: user["age"]);
//     TextEditingController email=TextEditingController(text: user["email"]);
//     TextEditingController pass=TextEditingController(text: user["password"]);
//     showDialog(context: context, 
//     builder: (context){
//       return AlertDialog(
//         title: Text("User Edit form"),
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
//             onPressed: ()async{
//               await update(
//                 docid,
//                 name.text,
//                 age.text,
//                 email.text,
//                 pass.text
//               );
//               Navigator.pop(context);
//             }, 
//             child: Text("Save")),

//             ElevatedButton(
//               onPressed: (){
//                 Navigator.pop(context);
//               }, child: Text("Cancel"))
//         ],
//       );
//     }
//     );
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

//                     ElevatedButton(onPressed: (){
//                       editdata(context,ids,user);
//                     }, 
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
