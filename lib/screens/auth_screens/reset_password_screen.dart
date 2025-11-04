// import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({Key? key, required this.ctx}) : super(key: key);

  final BuildContext ctx;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isLoading = false;
  String email = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).canvasColor,
        foregroundColor: Colors.grey,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Form(
                  key: formKey,
                  child: TextFormField(
                    // key: formKey,
                    validator: (value) {
                      if (!value!.contains('@') || value.length < 5) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      email = value!;
                    },

                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Enter your Email',
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            resetPassword(context);
                          },
                    child: isLoading
                        ? const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(),
                          )
                        : const Text(
                            'Reset Password',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future resetPassword(ctx) async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      String errorMsg ='';
      setState(() {
        isLoading = true;
      });
      try {
        FocusScope.of(ctx).unfocus();
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
        Navigator.of(ctx).pop();
        ScaffoldMessenger.of(widget.ctx).showSnackBar(
          const SnackBar(
            content: Text(
              'We send reset password link to your email.\nPlease check your email',
            ),
          ),
        );
      } on FirebaseAuthException catch (e) {
        setState(() {
          isLoading = false;
        });
        errorMsg= e.code;
      } catch (e) {
        setState(() {
          isLoading = false;
        });
        errorMsg= e.toString();
      }
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(errorMsg)));
    }
  }
}
