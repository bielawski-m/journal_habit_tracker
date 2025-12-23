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
    * be able to group together habits into routines
    */
    return Placeholder();
  }
}
