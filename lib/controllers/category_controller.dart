import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class CategoryController {
  static const String baseUrl = 'https://fake-store-api.mock.beeceptor.com';

  Future<List<String>> fetchCategories() async {
    try {
      log('Fetching categories from: $baseUrl/api/categories');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/categories'),
        headers: {'Content-Type': 'application/json'},
      );

      log('Categories API Response Status: ${response.statusCode}');
      log('Categories API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        List<dynamic> categoriesData;
        if (responseData is List) {
          categoriesData = responseData;
        } else if (responseData is Map && responseData.containsKey('categories')) {
          categoriesData = responseData['categories'];
        } else if (responseData is Map && responseData.containsKey('data')) {
          categoriesData = responseData['data'];
        } else {
          log('Unknown categories response format, using sample data');
          return _getSampleCategories();
        }

        final categories = categoriesData.map((category) {
          if (category is String) {
            return category;
          } else if (category is Map) {
            return category['name']?.toString() ?? 
                   category['categoryName']?.toString() ?? 
                   category['category']?.toString() ?? 
                   'Unknown';
          }
          return category.toString();
        }).toList();

        log('Successfully parsed ${categories.length} categories from API');
        return categories.isEmpty ? _getSampleCategories() : categories;
      } else {
        log('HTTP Error: ${response.statusCode}, using sample categories');
        return _getSampleCategories();
      }
    } catch (error) {
      log('Error fetching categories: $error, using sample categories');
      return _getSampleCategories();
    }
  }

  Future<List<String>> fetchSubCategories() async {
    try {
      log('Fetching subcategories from: $baseUrl/api/subcategories');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/subcategories'),
        headers: {'Content-Type': 'application/json'},
      );

      log('Subcategories API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        List<dynamic> subcategoriesData;
        if (responseData is List) {
          subcategoriesData = responseData;
        } else if (responseData is Map && responseData.containsKey('subcategories')) {
          subcategoriesData = responseData['subcategories'];
        } else if (responseData is Map && responseData.containsKey('data')) {
          subcategoriesData = responseData['data'];
        } else {
          return _getSampleSubCategories();
        }

        final subcategories = subcategoriesData.map((subcategory) {
          if (subcategory is String) {
            return subcategory;
          } else if (subcategory is Map) {
            return subcategory['name']?.toString() ?? 
                   subcategory['subCategoryName']?.toString() ?? 
                   subcategory['subcategory']?.toString() ?? 
                   'Unknown';
          }
          return subcategory.toString();
        }).toList();

        return subcategories;
      } else {
        return _getSampleSubCategories();
      }
    } catch (error) {
      log('Error fetching subcategories: $error');
      return _getSampleSubCategories();
    }
  }

  List<String> _getSampleCategories() {
    return [
      'Electronics',
      'Fashion',
      'Home & Garden',
      'Sports & Outdoors',
      'Books',
      'Toys & Games',
      'Beauty & Personal Care',
      'Automotive',
    ];
  }

  List<String> _getSampleSubCategories() {
    return [
      'Smartphones',
      'Laptops',
      'TVs',
      'Audio',
      'Clothing',
      'Shoes',
      'Accessories',
      'Furniture',
    ];
  }
}
