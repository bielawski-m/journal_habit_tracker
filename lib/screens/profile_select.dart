//TODO profile select screen -> do right now, make it work with sqflite
import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class ProfileSelect extends StatefulWidget {
  const ProfileSelect({super.key});

  @override
  State<ProfileSelect> createState() => _ProfileSelectState();
}

class _ProfileSelectState extends State<ProfileSelect> {
  final DatabaseService _databaseService = DatabaseService();
  //TODO -> get all profile rows
  //TODO -> make a make a new profile button

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile Select'), centerTitle: true),
      body: ListView(children: <Widget>[]),
    );
  }
}
