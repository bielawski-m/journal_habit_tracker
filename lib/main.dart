import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/account_screen/account_login.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tracker',
      debugShowCheckedModeBanner: false,
      home: AccountLogin(),
    );
  }
}

// running on laptop -> cd into android then 'flutter run'
