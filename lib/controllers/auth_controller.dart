import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iosapp/utils/manage_http_response.dart';
import 'package:iosapp/views/screens/main_screen.dart';

class AuthController {
  // Use your actual API endpoint or for Android emulator use 10.0.2.2
  static const String baseUrl = 'http://10.0.2.2:3000'; // For Android emulator
  // static const String baseUrl = 'http://YOUR_ACTUAL_IP:3000'; // For real device
  // static const String baseUrl = 'https://your-api-domain.com'; // For production
  
  // Step 4-5: Create SignIn Function with required parameters
  Future<void> signInUsers({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    
    // Step 7: Implement Try-Catch block
    try {
      // Step 8: Make HTTP Post Request
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'), // Login API endpoint
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      // Step 9: Handle API Response using response handler
      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          // Step 10: Display SnackBar on successful sign-in
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login successful! Welcome back.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          
          // Navigate to main screen and remove all previous routes
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
            (route) => false, // This removes all previous routes
          );
          
          // Optional: Store user data/token for future use
          if (response.statusCode == 200) {
            final responseData = jsonDecode(response.body);
            // Store token or user data here if needed
            // Example: SharedPreferences, secure storage, etc.
            log('Login response: $responseData', name: 'AuthController');
          }
        },
      );
      
    } catch (error) {
      // Step 11: Log Errors in catch block
      log('SignIn API Error: $error', name: 'AuthController');
      
      // Display network error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network error. Please check your connection and try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}
