// Debug API Service with Sample Data
// This will show sample data while we fix the API connection

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:iosapp/models/product.dart';
import 'package:iosapp/models/banner.dart';
import 'package:iosapp/models/category.dart';
import 'package:iosapp/config/api_config.dart';

class DebugApiService {
  static String get baseUrl => ApiConfig.baseUrl;
  static Map<String, String> get headers => ApiConfig.headers;

  // Sample data for testing
  static List<AppBanner> getSampleBanners() {
    return [
      AppBanner(
        id: '1',
        title: 'Summer Sale',
        description: 'Up to 50% off on all items',
        imageUrl: 'https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=800',
        isActive: true,
      ),
      AppBanner(
        id: '2',
        title: 'New Collection',
        description: 'Check out our latest arrivals',
        imageUrl: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
        isActive: true,
      ),
      AppBanner(
        id: '3',
        title: 'Electronics Deal',
        description: 'Best prices on electronics',
        imageUrl: 'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=800',
        isActive: true,
      ),
    ];
  }

  static List<Category> getSampleCategories() {
    return [
      Category(
        id: '1',
        name: 'Electronics',
        description: 'Phones, laptops, and gadgets',
        image: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400',
        isActive: true,
      ),
      Category(
        id: '2',
        name: 'Fashion',
        description: 'Clothing and accessories',
        image: 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400',
        isActive: true,
      ),
      Category(
        id: '3',
        name: 'Home & Garden',
        description: 'Furniture and home decor',
        image: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400',
        isActive: true,
      ),
      Category(
        id: '4',
        name: 'Sports',
        description: 'Sports equipment and gear',
        image: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        isActive: true,
      ),
    ];
  }

  static List<Product> getSampleProducts() {
    return [
      Product(
        id: '1',
        productName: 'iPhone 15 Pro',
        description: 'Latest iPhone with Pro camera system',
        productPrice: 999.99,
        images: [
          'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400',
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400',
        ],
        category: 'Electronics',
        subCategory: 'Phones',
        popular: true,
        recommend: true,
        quantity: 50,
      ),
      Product(
        id: '2',
        productName: 'Samsung Galaxy S24',
        description: 'Flagship Android phone with AI features',
        productPrice: 849.99,
        images: [
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400',
        ],
        category: 'Electronics',
        subCategory: 'Phones',
        popular: true,
        recommend: false,
        quantity: 30,
      ),
      Product(
        id: '3',
        productName: 'Nike Air Max',
        description: 'Comfortable running shoes',
        productPrice: 129.99,
        images: [
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
        ],
        category: 'Sports',
        subCategory: 'Shoes',
        popular: false,
        recommend: true,
        quantity: 100,
      ),
      Product(
        id: '4',
        productName: 'MacBook Pro',
        description: 'Powerful laptop for professionals',
        productPrice: 1999.99,
        images: [
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
        ],
        category: 'Electronics',
        subCategory: 'Laptops',
        popular: true,
        recommend: true,
        quantity: 20,
      ),
    ];
  }

  // Try API first, fallback to sample data
  static Future<List<AppBanner>> getBanners() async {
    try {
      print('🔍 Trying to fetch banners from: $baseUrl/api/banners');
      final response = await http.get(
        Uri.parse('$baseUrl/api/banners'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ Banners API success: ${response.body}');
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => AppBanner.fromJson(json)).toList();
      } else {
        print('❌ Banners API failed with status: ${response.statusCode}');
        throw Exception('Failed to load banners: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ Banners API error: $e');
      print('📝 Using sample banner data');
      return getSampleBanners();
    }
  }

  static Future<List<Category>> getCategories() async {
    try {
      print('🔍 Trying to fetch categories from: $baseUrl/api/categories');
      final response = await http.get(
        Uri.parse('$baseUrl/api/categories'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ Categories API success');
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        print('❌ Categories API failed with status: ${response.statusCode}');
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ Categories API error: $e');
      print('📝 Using sample category data');
      return getSampleCategories();
    }
  }

  static Future<List<Product>> getAllProducts() async {
    try {
      print('🔍 Trying to fetch products from: $baseUrl/api/products');
      final response = await http.get(
        Uri.parse('$baseUrl/api/products'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ Products API success');
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        print('❌ Products API failed with status: ${response.statusCode}');
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ Products API error: $e');
      print('📝 Using sample product data');
      return getSampleProducts();
    }
  }

  static Future<List<Product>> getPopularProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/popular'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load popular products');
      }
    } catch (e) {
      print('⚠️ Popular products API error: $e');
      return getSampleProducts().where((p) => p.popular).toList();
    }
  }

  static Future<List<Product>> getRecommendedProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/recommended'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recommended products');
      }
    } catch (e) {
      print('⚠️ Recommended products API error: $e');
      return getSampleProducts().where((p) => p.recommend).toList();
    }
  }
}
