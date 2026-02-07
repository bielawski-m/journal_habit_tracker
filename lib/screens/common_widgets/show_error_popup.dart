import 'package:flutter/material.dart';

class ShowErrorPopup {
  static void showError(BuildContext context, String text) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text), backgroundColor: Colors.red));
  }
}
