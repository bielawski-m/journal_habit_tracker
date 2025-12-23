//TODO make account login after finshing offline-first logic
// when doing this, allow user to go from profile_select to account_login, however add a pop-up like 'this will log you out'
import 'package:flutter/material.dart';
import '../profile_screen/profile_select.dart';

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
