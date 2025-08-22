import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void manageHttpResponse({
  required http.Response response,
  required BuildContext context,
  required VoidCallback onSuccess,
}) {
  switch (response.statusCode) {
    case 200:
    case 201:
      onSuccess();
      break;
    case 400:
      showSnackBar(context, 'Bad Request - Invalid credentials');
      break;
    case 401:
      showSnackBar(context, 'Invalid email or password');
      break;
    case 500:
      showSnackBar(context, 'Server error. Please try again later');
      break;
    default:
      showSnackBar(context, 'Something went wrong. Please try again');
      break;
  }
}

void showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
      duration: Duration(seconds: 3),
    ),
  );
}
