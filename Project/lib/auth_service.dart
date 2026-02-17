import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:work/Home.dart';


class AuthService {
  AuthService._();
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // 🔑 Tumhari Web Client ID
  static const String _webClientId =
      '843218674964-squdep25q7958i488k0hpqil8e710494.apps.googleusercontent.com';

  /// Call this once in `main()` after Firebase.initializeApp(...)
  static Future<void> initGoogle() async {
    // v7 API: singleton + initialize
    await GoogleSignIn.instance.initialize(
      clientId: _webClientId,
      // serverClientId: '<OPTIONAL_SERVER_CLIENT_ID>', // (agar backend code exchange chahiye)
      // hostedDomain: '<OPTIONAL_DOMAIN>',
    );

    // Lightweight silent sign-in (ignore if it throws)
    try {
      await GoogleSignIn.instance.attemptLightweightAuthentication();
    } catch (_) {}
  }

  /// Google Sign-in (Web + Mobile)
static Future<User?> signInWithGoogle(BuildContext context) async {
  try {
    User? user;
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      final UserCredential cred = await _auth.signInWithPopup(provider);
      user = cred.user;
    } else {
      final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
      final GoogleSignInAuthentication tokens = await account.authentication;
      final oauthCred = GoogleAuthProvider.credential(
        idToken: tokens.idToken,
      );
      final UserCredential cred = await _auth.signInWithCredential(oauthCred);
      user = cred.user;
    }

    if (user != null) {
      // Insert user data into Firestore if not exists
      final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snapshot = await userDoc.get();
      if (!snapshot.exists) {
        await userDoc.set({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'password': '', // Google sign-in users ka password nahi hota
          'profileImage': user.photoURL ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      // Navigate to Home.dart
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Home()),
      );
    }
    return user;
  } catch (e) {
    print('❌ Google Sign-in Error: $e');
    return null;
  }
}

  

  static Future<void> signOut() async {
    await _auth.signOut();
    // Also sign out of Google on supported platforms
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    // Also sign out of Facebook

  }
}