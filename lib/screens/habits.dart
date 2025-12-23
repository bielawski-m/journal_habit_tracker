import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';

//TODO: work on home page
class HomePage extends StatefulWidget {
  const HomePage({required Profile profile, super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    /*functionality needed:
    * button to create a habit
    * -> new screen
    * be able to see all habits
    * -> be able to check off habits
    * --> habit to end of list. crossed out (potential list of (habit, bool)
    * -> pressing results in pop-up, change data about entry
    * --> change at what time it was completed (include 'past midnight' option)
    * --> (rep act) whether they said y/n
    * --> (per) % they put
    * --> (jou) text entered for each response
    * --> add images to each entry
    * be able to create routines
    * -> new screen
    * habits should have a 'manage' button
    * -> new screen
    * the user should have the ability to see habits for days that've already happened
    * -> the user should be able to change the data for these days as they would for the current one
    * the user should be able to navigate to other screens through a bottom navigation bar
    * -> 'habits', 'analytics', 'settings'
    */
    return Placeholder();
  }
}
