import 'package:fitme_app/providers/auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  bool _obscureText1 = true;
  bool _obscureText2 = true;

  String email = '';
  String password = '';
  bool isLoading = false;

  signUp() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();
    setState(() {
      isLoading = true;
    });
    if (await Provider.of<Auth>(context, listen: false).signUp(context, email, password) ==
        true) {
      setState(() {
        isLoading = false;
      });
      Navigator.of(context).pushNamedAndRemoveUntil('addData', (route) => false);
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).canvasColor,
        foregroundColor: Colors.grey,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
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
                  buildTextFormField(
                    keyboardType: TextInputType.emailAddress,
                    hintText: 'Enter your Email',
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
                  buildTextFormField(
                    controller: _controller,
                    obscureText: _obscureText1,
                    keyboardType: TextInputType.visiblePassword,
                    hintText: 'Enter your password',
                    validator: (value) {
                      if (value!.length < 6) {
                        return 'Password is too short!';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      password = value!;
                    },
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureText1 = !_obscureText1;
                        });
                      },
                      icon: Icon(
                        _obscureText1 ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey[550],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    '    Confirm Password',
                    style: TextStyle(fontSize: 15, color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  buildTextFormField(
                    obscureText: _obscureText2,
                    hintText: 'Enter your password again',
                    validator: (value) {
                      if (value!.isEmpty || value != _controller.text) {
                        return 'Password do not match!';
                      }
                      return null;
                    },
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureText2 = !_obscureText2;
                        });
                      },
                      icon: Icon(
                        _obscureText2 ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey[550],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : signUp,
                      child: isLoading
                          ? const SizedBox(
                              width: 25,
                              height: 25,
                              child: CircularProgressIndicator(),
                            )
                          : const Text(
                              'Sign Up',
                            ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('I already have an account'),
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

  TextFormField buildTextFormField({
    TextInputType? keyboardType,
    String? hintText,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
    bool obscureText = false,
    TextEditingController? controller,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      autocorrect: false,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        suffixIcon: suffixIcon,
        hintText: hintText,
      ),
      validator: validator,
      onSaved: onSaved,
    );
  }
}
