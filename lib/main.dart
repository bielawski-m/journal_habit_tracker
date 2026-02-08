import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/profiles_screen/profiles.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';

void main() {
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
      home: ProfileSelect(),
    );
  }
}

// time plan
//TODO: below

// comments on all parts where i got help from other websites through references on nea.docx
