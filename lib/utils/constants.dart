import 'package:flutter/material.dart';

class AppConstants {
  static const Color primaryColor = Colors.blue;
  static const Color secondaryColor = Colors.red;
  static const Color backgroundColor = Colors.white;

  static const TextStyle titleTextStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: primaryColor,
  );

  static const TextStyle subtitleTextStyle = TextStyle(
    fontSize: 18,
    color: Colors.black54,
  );

  static const String emptyFavoritesMessage = "You have no favorite products yet.";
}
