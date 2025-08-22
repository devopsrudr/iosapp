import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:iosapp/models/app_banner.dart';

class BannerController {
  static const String baseUrl = 'http://10.0.2.2:3000'; // Android emulator
  // static const String baseUrl = 'http://localhost:3000'; // iOS simulator
  
  Future<List<AppBanner>> fetchBanners() async {
    try {
      log('Fetching banners from: $baseUrl/api/banners');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/banners'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout: Server is not responding');
        },
      );

      log('Response status: ${response.statusCode}');
      log('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        List<dynamic> bannersJson;
        if (responseData is List) {
          bannersJson = responseData;
        } else if (responseData['banners'] != null) {
          bannersJson = responseData['banners'];
        } else if (responseData['data'] != null) {
          bannersJson = responseData['data'];
        } else {
          bannersJson = [];
        }

        List<AppBanner> banners = bannersJson
            .map((json) => AppBanner.fromJson(json))
            .where((banner) => banner.isActive)
            .toList();

        log('Successfully fetched ${banners.length} banners');
        return banners;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on SocketException catch (e) {
      log('Network error: $e');
      // Return mock data as fallback
      return _getMockBanners();
    } on HttpException catch (e) {
      log('HTTP error: $e');
      return _getMockBanners();
    } on FormatException catch (e) {
      log('JSON parsing error: $e');
      return _getMockBanners();
    } catch (error) {
      log('Unexpected error: $error');
      return _getMockBanners();
    }
  }

  // Mock data as fallback
  List<AppBanner> _getMockBanners() {
    return [
      AppBanner(
        id: '1',
        title: 'Summer Sale',
        imageUrl: 'https://via.placeholder.com/400x170/FF6B6B/FFFFFF?text=Summer+Sale',
        description: 'Amazing summer deals',
        isActive: true,
      ),
      AppBanner(
        id: '2',
        title: 'New Arrivals',
        imageUrl: 'https://via.placeholder.com/400x170/4ECDC4/FFFFFF?text=New+Arrivals',
        description: 'Check out our new products',
        isActive: true,
      ),
      AppBanner(
        id: '3',
        title: 'Special Offer',
        imageUrl: 'https://via.placeholder.com/400x170/45B7D1/FFFFFF?text=Special+Offer',
        description: 'Limited time offer',
        isActive: true,
      ),
    ];
  }
}
