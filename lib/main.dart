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

// change manual_notifications to notifications, and manual_notification_days to notification_days, using habit_details to query what the notification type is to not have redundancy
// -> go through all repositories and ensure this doesnt break shit

// on deleting a profile/habit, go through the notification days and delete said notification_service_ids from the notif service

// automatic notification kde

// wrap all simultaneous db calls in repositories in transactions for data safety 

// comments on all parts where i got help from other websites through references on nea.docx