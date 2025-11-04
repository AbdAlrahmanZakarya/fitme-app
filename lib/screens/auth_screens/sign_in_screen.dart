import 'dart:io';

import 'package:fitme_app/providers/auth.dart';
import 'package:provider/provider.dart';

import './reset_password_screen.dart';
import 'package:flutter/material.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  var _obscureText = true;
  String email = '';
  String password = '';
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  Future logIn() async {
    FocusScope.of(context).unfocus();
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      setState(() {
        _isLoading = true;
      });
      if (await Provider.of<Auth>(context, listen: false).logIn(context, email, password) !=
          true) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: _isGoogleLoading
              ? const CircularProgressIndicator.adaptive()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '    Email',
                          style: TextStyle(fontSize: 15, color: Colors.black),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          autocorrect: false,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'Enter your Email',
                          ),
                          validator: (value) {
                            if (!value!.contains('@') || value.length < 5) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                          onSaved: (value) {
                            email = value!;
                          },
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          '    Password',
                          style: TextStyle(fontSize: 15, color: Colors.black),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          autocorrect: false,
                          obscureText: _obscureText,
                          keyboardType: TextInputType.visiblePassword,
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscureText = !_obscureText;
                                });
                              },
                              icon: Icon(
                                _obscureText ? Icons.visibility : Icons.visibility_off,
                                color: Colors.grey[550],
                              ),
                            ),
                            hintText: 'Enter password',
                          ),
                          validator: (value) {
                            if (value!.length < 6) {
                              return 'Password is too short!';
                            }
                            return null;
                          },
                          onSaved: (value) {
                            password = value!;
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                                  builder: (ctx) => ResetPasswordScreen(ctx: ctx))),
                              child: const Text('Forgot password?'),
                            ),
                          ],
                        ),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : logIn,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 25,
                                    height: 25,
                                    child: CircularProgressIndicator(),
                                  )
                                : const Text(
                                    'Sign In',
                                  ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Divider(),
                        ),
                        buildGoogleSignInBtn(context),
                        if (Platform.isIOS) ...[
                          const SizedBox(height: 32),
                          buildAppleSignInBtn(context),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                Navigator.of(context).pushNamed('signUp');
                              },
                              child: const Text('Create an account'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget buildGoogleSignInBtn(ctx) {
    return SizedBox(
      height: 45,
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Image.asset(
          'assets/icons/google.png',
          width: 28,
        ),
        label: const Text('Or sign in with Google'),
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all(const Color.fromRGBO(51, 51, 51, 1)),
        ),
        onPressed: () async {
          setState(() {
            _isGoogleLoading = true;
          });
          if (await Provider.of<Auth>(context, listen: false).signInWithGoogle(ctx) != true) {
            setState(() {
              _isGoogleLoading = false;
            });
          }
          // await Provider.of<Auth>(context, listen: false)
          //     .signInWithGoogle(ctx)
          //     .then((value) => setState(() => _isGoogleLoading = false));
          // setState(() {
          //   _isGoogleLoading = false;
          // });
        },
      ),
    );
  }

  Widget buildAppleSignInBtn(ctx) {
    return SizedBox(
      height: 45,
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Image.asset(
          'assets/icons/apple.png',
          width: 28,
        ),
        label: const Text('Or sign in with Apple'),
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all(const Color.fromRGBO(51, 51, 51, 1)),
        ),
        onPressed: () {},
      ),
    );
  }
}
