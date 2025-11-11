import 'package:flutter/material.dart';
import 'package:tp7_front/screens/login.dart';
import 'package:tp7_front/screens/dashboard.dart';
import 'package:tp7_front/services/auth_service.dart';
import 'package:tp7_front/models/user.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  User? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkAutoLogin();
  }

  void _checkAutoLogin() async {
    User? user = await AuthService.autoLogin();
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _user != null ? Dashboard(user: _user!) : const Login(),
    );
  }
}
