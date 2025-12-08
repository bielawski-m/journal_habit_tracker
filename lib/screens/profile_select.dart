//TODO profile select screen -> do right now, make it work with sqflite
import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/services/profile_select_repository.dart';

class ProfileSelect extends StatefulWidget {
  const ProfileSelect({super.key});
  // final DatabaseService _databaseService = DatabaseService();
  @override
  State<ProfileSelect> createState() => _ProfileSelectState();
}

class _ProfileSelectState extends State<ProfileSelect> {
  // final DatabaseService _databaseService = DatabaseService();
  late Future<Map<String, dynamic>> profileData;
  //TODO -> get all profile rows
  //TODO -> make a make a new profile button

  @override
  void initState() {
    super.initState();
    //TODO delete dummy test
    // ProfileSelectRepository().addDummyProfileData();
    profileData = ProfileSelectRepository().loadProfileData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile Select'), centerTitle: true),
      body: FutureBuilder(
        future: profileData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('error: ${snapshot.error}'));
          }

          final data = snapshot.data!;
          final rowCount = data['profileRowCount'];
          final rowData = data['profileRowData'];

          // what appears when app loads
          return Text('$rowCount, $rowData');
        },
      ),
    );
  }
}
