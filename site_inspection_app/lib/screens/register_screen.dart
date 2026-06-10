import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Create Account",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const SizedBox(
              height: 30,
            ),

            TextField(
              controller:
                  emailController,

              decoration:
                  const InputDecoration(
                labelText: "Email",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            TextField(
              controller:
                  passwordController,

              obscureText: true,

              decoration:
                  const InputDecoration(
                labelText: "Password",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            TextField(
              controller:
                  confirmPasswordController,

              obscureText: true,

              decoration:
                  const InputDecoration(
                labelText:
                    "Confirm Password",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 30,
            ),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () async {

                  if (passwordController.text !=
                      confirmPasswordController.text) {

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Passwords do not match",
                        ),
                      ),
                    );

                    return;
                  }

                  final response =
                      await http.post(

                    Uri.parse(
                      'http://localhost:8000/api/register',
                    ),

                    headers: {
                      'Content-Type':
                          'application/json',
                    },

                    body: jsonEncode({

                      'email':
                          emailController.text,

                      'password':
                          passwordController.text,
                    }),
                  );

                  if (response.statusCode ==
                      201) {

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Account Created",
                        ),
                      ),
                    );

                    Navigator.pop(
                      context,
                    );

                  } else {

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Registration Failed",
                        ),
                      ),
                    );
                  }
                },

                child: const Text(
                  "REGISTER",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}