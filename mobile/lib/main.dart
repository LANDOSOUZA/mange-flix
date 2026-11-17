import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  runApp(const MangeFlixApp());
}

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mange Flix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
