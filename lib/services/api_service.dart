import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iosapp/models/product.dart';
import 'package:iosapp/models/banner.dart';
import 'package:iosapp/models/category.dart';
import 'package:iosapp/config/api_config.dart';

class ApiService {
  // Using configuration from api_config.dart
  static String get baseUrl => ApiConfig.baseUrl;
  static Map<String, String> get headers => ApiConfig.headers;
  static Map<String, String> getAuthHeaders(String? token) => ApiConfig.getAuthHeaders(token);

  // ========== 1. Authentication API (/api/auth) ==========
  
  // POST /api/auth/register - User registration
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConfig.register}'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Registration error: $e');
    }
  }

  // POST /api/auth/login - User login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConfig.login}'),
        headers: headers,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }

  // ========== 2. Banner API (/api/banners) ==========
  
  // GET /api/banners - Get all banners
  static Future<List<AppBanner>> getBanners() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/banners'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => AppBanner.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load banners: ${response.body}');
      }
    } catch (e) {
      throw Exception('Banners error: $e');
    }
  }

  // POST /api/banners - Create banner (Admin functionality)
  static Future<Map<String, dynamic>> createBanner({
    required String title,
    required String imageUrl,
    String? description,
    String? token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/banners'),
        headers: getAuthHeaders(token),
        body: jsonEncode({
          'title': title,
          'imageUrl': imageUrl,
          if (description != null) 'description': description,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create banner: ${response.body}');
      }
    } catch (e) {
      throw Exception('Create banner error: $e');
    }
  }

  // ========== 3. Category API (/api/categories) ==========
  
  // GET /api/categories - Get all categories
  static Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/categories'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories: ${response.body}');
      }
    } catch (e) {
      throw Exception('Categories error: $e');
    }
  }

  // POST /api/categories - Create category (Admin functionality)
  static Future<Map<String, dynamic>> createCategory({
    required String name,
    String? description,
    String? image,
    String? token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/categories'),
        headers: getAuthHeaders(token),
        body: jsonEncode({
          'name': name,
          if (description != null) 'description': description,
          if (image != null) 'image': image,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create category: ${response.body}');
      }
    } catch (e) {
      throw Exception('Create category error: $e');
    }
  }

  // ========== 4. Subcategory API (/api/subcategories) ==========
  
  // GET /api/subcategories - Get all subcategories with pagination
  static Future<List<dynamic>> getSubcategories({int page = 1, int limit = 10}) async {
    try {
      final String url = page > 0 && limit > 0 
          ? '$baseUrl/api/subcategories?page=$page&limit=$limit'
          : '$baseUrl/api/subcategories';
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load subcategories: ${response.body}');
      }
    } catch (e) {
      throw Exception('Subcategories error: $e');
    }
  }

  // POST /api/subcategories - Create subcategory (Admin functionality)
  static Future<Map<String, dynamic>> createSubcategory({
    required String name,
    required String categoryId,
    String? description,
    String? token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/subcategories'),
        headers: getAuthHeaders(token),
        body: jsonEncode({
          'name': name,
          'categoryId': categoryId,
          if (description != null) 'description': description,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create subcategory: ${response.body}');
      }
    } catch (e) {
      throw Exception('Create subcategory error: $e');
    }
  }

  // ========== 5. Product API (/api/products) ==========
  
  // GET /api/products/test - Test endpoint
  static Future<Map<String, dynamic>> testProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/test'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Test failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Test error: $e');
    }
  }

  // GET /api/products - Get all products with pagination
  static Future<List<Product>> getAllProducts({int page = 1, int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products?page=$page&limit=$limit'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load all products: ${response.body}');
      }
    } catch (e) {
      throw Exception('All products error: $e');
    }
  }

  // GET /api/products - Get all products (non-paginated for backward compatibility)
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products: ${response.body}');
      }
    } catch (e) {
      throw Exception('Products error: $e');
    }
  }

  // GET /api/products/category/:category - Get products by category with pagination
  static Future<List<Product>> getProductsByCategory(String category, {int page = 1, int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/category/$category?page=$page&limit=$limit'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products by category: ${response.body}');
      }
    } catch (e) {
      throw Exception('Products by category error: $e');
    }
  }

  // GET /api/products/popular - Get popular products with pagination
  static Future<List<Product>> getPopularProducts({int page = 1, int limit = 10}) async {
    try {
      final String url = page > 0 && limit > 0 
          ? '$baseUrl/api/products/popular?page=$page&limit=$limit'
          : '$baseUrl/api/products/popular';
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load popular products: ${response.body}');
      }
    } catch (e) {
      throw Exception('Popular products error: $e');
    }
  }

  // GET /api/products/recommended - Get recommended products with pagination
  static Future<List<Product>> getRecommendedProducts({int page = 1, int limit = 10}) async {
    try {
      final String url = page > 0 && limit > 0 
          ? '$baseUrl/api/products/recommended?page=$page&limit=$limit'
          : '$baseUrl/api/products/recommended';
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recommended products: ${response.body}');
      }
    } catch (e) {
      throw Exception('Recommended products error: $e');
    }
  }

  // POST /api/products - Create product (Admin functionality)
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required String description,
    required double price,
    required String categoryId,
    required List<String> images,
    String? token,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final requestBody = {
        'name': name,
        'description': description,
        'price': price,
        'categoryId': categoryId,
        'images': images,
        ...?additionalData,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/api/products'),
        headers: getAuthHeaders(token),
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create product: ${response.body}');
      }
    } catch (e) {
      throw Exception('Create product error: $e');
    }
  }
}
