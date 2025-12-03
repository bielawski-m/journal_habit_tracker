//TODO make account login after finshing offline-first logic
import 'package:flutter/material.dart';
import 'package:sqflite/sqlite_api.dart';
import './profile_select.dart';

class AccountLogin extends StatefulWidget {
  const AccountLogin({super.key});

  @override
  State<AccountLogin> createState() => _AccountLoginState();
}

class _AccountLoginState extends State<AccountLogin> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProfileSelect(),
          fullscreenDialog: true,
        ),
      );
    });
    return Scaffold(backgroundColor: Colors.red);
  }
}
