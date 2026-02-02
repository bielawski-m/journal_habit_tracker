import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/account_screen/account_login.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';

void main() {
  //TODO: wrap all db calls occurring in order in transactions for data safety
  //TODO: INLINE COMMMENTS ON ALL PRTS WHERE I GOT HELP FROM ELSEWISE WEBSITES
  WidgetsFlutterBinding.ensureInitialized();
  NotificationService().initNotification();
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
