import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/screens/profiles_screen/profiles.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notificationService = NotificationService();
  await notificationService.initNotification();
  await notificationService.cancelOrphanedNotifications();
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
