import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iosapp/models/user.dart';
import 'package:iosapp/utils/manage_http_response.dart';
import 'package:iosapp/views/screens/authentication_screens/login_screen.dart';

class VendorController {
  static const String baseUrl = 'http://10.0.2.2:3000';
  
  Future<void> signUpVendor({
    required String fullName,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    
    try {
      User vendor = User(
        id: '',
        username: fullName,
        email: email,
        password: password,
      );

      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(vendor.toJson()),
      );

      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account has been created for you'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          
          // Navigate to login screen after successful registration
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        },
      );
      
    } catch (error) {
      log('SignUp API Error: $error', name: 'VendorController');
      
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
