// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fitme_app/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Auth with ChangeNotifier {
  File? pickedImage;
  final ImagePicker picker = ImagePicker();
  final auth = FirebaseAuth.instance;

  Future<bool?> logIn(BuildContext context, String email, String password) async {
    String errorMsg = '';
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
      await checkData(context);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        errorMsg = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        errorMsg = 'Wrong password provided for that user.';
      } else {
        errorMsg = e.code;
      }
    } catch (e) {

      errorMsg = e.toString();
    }
    showErrorSnackBar(errorMsg, context);
  }

  Future<bool?> signUp(BuildContext context, String email, String password) async {
    String errorMsg = '';

    try {
      await auth.createUserWithEmailAndPassword(email: email, password: email);
      User? user = auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        errorMsg = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMsg = 'The account already exists for that email.';
      } else {
        errorMsg = e.code;
      }
    } catch (e) {
      errorMsg = e.toString();
    }
    showErrorSnackBar(errorMsg, context);
  }

  Future checkData(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    User? user = auth.currentUser;
    try {
      var a = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
      if (a.exists) {
        prefs.setBool('isFData', true);
        Navigator.of(context).pushReplacementNamed('home');
      } else {
        Navigator.of(context).pushReplacementNamed('addData');
      }
    } catch (e) {
      print('\n2\n2\n2\n2\n2\n2\n\n\n\n\n $e \n\n\n\n\n\n\n\n\n\n\n');
      rethrow;
    }
  }

  void showErrorSnackBar(String errorMessage, context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
      ),
    );
  }

  Future<bool?> signInWithGoogle(ctx) async {
    String errorMsg = '';
    try {
      await GoogleSignIn().signOut();
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      // Obtain the auth details from the request
      final GoogleSignInAuthentication? googleAuth = await googleUser!.authentication;
      // Create a new credential
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );
      // Once signed in, return the UserCredential
      await auth.signInWithCredential(credential);
      await checkData(ctx);
      return true;
    } on FirebaseAuthException catch (e) {
      errorMsg = e.code;
      await GoogleSignIn().signOut();
    } on PlatformException catch (e) {
      errorMsg = e.code;
      await GoogleSignIn().signOut();
    } catch (e) {
      errorMsg = e.toString();
    }
    showErrorSnackBar(errorMsg, ctx);
  }

  Future<bool?> saveData(BuildContext context, UserData userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    User user = auth.currentUser!;
    String? url;

    try {
      if (pickedImage != null) {
        final ref =
            FirebaseStorage.instance.ref().child('Users Images').child(user.uid + '.jpg');
        await ref.putFile(pickedImage!).catchError((error) => throw error.code);
        url = await ref.getDownloadURL();
      }
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(userData.toMap(url ??
              'https://firebasestorage.googleapis.com/v0/b/fitme-app-55303.appspot.com/o/Users%20Images%2Fdefault_profile_image.png?alt=media&token=e34c705d-0c92-4deb-af92-0429caaf63cb'))
          .catchError((error) => throw error.code);

      prefs.setBool('isFData', true);

      return true;
    } catch (e) {
      showErrorSnackBar(e.toString(), context);
    }
  }

  void pickImage(ImageSource src, BuildContext context) async {
    final XFile? pickedImageFile = await picker.pickImage(source: src, imageQuality: 20);
    if (pickedImageFile != null) {
      pickedImage = File(pickedImageFile.path);
      notifyListeners();
      print(await getFileSize(pickedImageFile.path));
    } else {
      showErrorSnackBar('No Image Selected', context);
    }
  }

  Future<String> getFileSize(String filepath) async {
    var file = File(filepath);
    int bytes = await file.length();
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = (log(bytes) / log(1024)).floor();
    return ((bytes / pow(1024, i)).toStringAsFixed(2)) + ' ' + suffixes[i];
  }

  showSrcBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 28, bottom: 16, right: 28, left: 28),
              child: Text(
                'Add Image:',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.blue,
                ),
              ),
            ),
            ListTile(
              title: const Text('from Camera.'),
              leading: const Icon(Icons.photo_camera_outlined, color: Colors.blue),
              contentPadding: const EdgeInsets.only(left: 28),
              onTap: () {
                pickImage(ImageSource.camera, context);
                Navigator.of(ctx).pop();
              },
            ),
            Container(
              margin: const EdgeInsets.only(left: 20, right: 20),
              height: 1,
              width: double.infinity,
              color: Colors.blue.withOpacity(0.1),
            ),
            ListTile(
              title: const Text('from Gallery'),
              leading: const Icon(Icons.image_outlined, color: Colors.blue),
              contentPadding: const EdgeInsets.only(left: 28),
              onTap: () {
                pickImage(ImageSource.gallery, context);
                Navigator.of(ctx).pop();
              },
            ),
            if (pickedImage != null)
              ListTile(
                title: const Text('Delete Image.'),
                leading: const Icon(Icons.delete, color: Colors.blue),
                contentPadding: const EdgeInsets.only(left: 28),
                onTap: () {
                  Navigator.of(ctx).pop();
                  pickedImage = null;
                  notifyListeners();
                },
              ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}
