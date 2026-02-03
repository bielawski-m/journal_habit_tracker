import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/profile_screen/profiles.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';

void main() {
  //TODO: wrap all db calls occurring in order in transactions for data safety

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

// automatic notification kde

// wrap all simultaneous db calls in repositories in transactions for data safety 
// -> change all queries to not be possible to sql inject

// comments on all parts where i got help from other websites through references on nea.docx