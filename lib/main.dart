// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fitme_app/providers/auth.dart';
import 'package:fitme_app/providers/comment_provider.dart';
import 'package:fitme_app/providers/post_provider.dart';
import 'package:fitme_app/screens/auth_screens/add_personal_data.dart';
import 'package:fitme_app/screens/auth_screens/sign_in_screen.dart';
import 'package:fitme_app/screens/auth_screens/sign_up_screen.dart';
import 'package:fitme_app/screens/home_screen.dart';
import 'package:fitme_app/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => Auth()),
          ChangeNotifierProvider(create: (_) => PostProvider()),
          ChangeNotifierProvider(create: (_) => CommentProvider()),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print('\n1\n1\n1\n1\n1\n\n\n\n\n\n $e \n\n\n\n\n\n\n\n\n\n\n');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        inputDecorationTheme: InputDecorationTheme(
          fillColor: Colors.grey.withOpacity(0.1),
          filled: true,
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(10.0),
          ),
        ),
      ),
      home: user == null
          ? const SignInScreen()
          : FutureBuilder<bool?>(
              future: checkData(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SplashScreen();
                } else if (snapshot.data == null || snapshot.hasError) {
                  return Scaffold(
                      body: Center(
                          child: Text(
                              'There are an error. Please try again later\n${snapshot.error.toString()}')));
                } else if (snapshot.data!) {
                  return const HomeScreen();
                } else {
                  return const AddPersonalData();
                }
              },
            ),
      routes: {
        'signUp': (ctx) => const SignUpScreen(),
        'signIn': (ctx) => const SignInScreen(),
        'addData': (ctx) => const AddPersonalData(),
        'home': (ctx) => const HomeScreen(),
      },
    );
  }

  Future<bool?> checkData(userId) async {
    print('-----------------------------------------------');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool? isFData = prefs.getBool('isFData');
      if (isFData == true) {
        print('------------------------- yes ----------------------');
        return true;
      }
      print('------------------------- No ----------------------');

      var a = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (a.exists) {
        print('Exists $a');
        return true;
      } else {
        print('Not exists');
        return false;
      }
    } catch (e) {
      print('\n2\n2\n2\n2\n2\n2\n\n\n\n\n $e \n\n\n\n\n\n\n\n\n\n\n');
    }
  }
}
