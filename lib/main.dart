import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/profile_screen/profiles.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';

void main() {
  //TODO: wrap all db calls occurring in order in transactions for data safety
  //TODO: INLINE COMMMENTS ON ALL PRTS WHERE I GOT HELP FROM ELSEWISE WEBSITES - check references on .docx then do rest accordingly
  //TODO: remove traces of account logic as now its all offline
  //TODO: on deleting a profile/habit, delete notifications from notifications

  //TODO: change manual notification to become notification and have it have a notification_type attribute ('automatic' 'manual') and from this whenever u do automatic sync u can run the algorithm and the algorithm algorithms and fguc,mk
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

// running on laptop -> cd into android then 'flutter run'
