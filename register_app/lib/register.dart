import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class MyRegister extends StatefulWidget {
  const MyRegister({super.key});


  @override
  State<MyRegister> createState() => _MyRegisterState();
}

class _MyRegisterState extends State<MyRegister> {
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

 Future<void> registerUser() async {
  if (email.text.trim().isEmpty || password.text.trim().isEmpty) {
    print("Please enter email and password");
    return;
  }

  try {
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.text.trim(),
      password: password.text.trim(),
    );
    print("User Registered: ${credential.user?.email}");
  } catch (e) {
    print("Error: $e");
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: registerUser,
              child: const Text("Register"),
            ),

            ElevatedButton(
              onPressed: (){
                Navigator.pushNamed(context, '/login');
            }, 
            child: Text("Login"))
          ],
        ),
      ),
    );
  }
}
