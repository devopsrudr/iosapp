import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:iosapp/models/product.dart';

class ProductController {
  static const String baseUrl = 'https://fake-store-api.mock.beeceptor.com';
  
  // Test API connection
  Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/test'),
        headers: {'Content-Type': 'application/json'},
      );
      log('Test API Response: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (error) {
      log('Test API Error: $error');
      return false;
    }
  }

  // Fetch all products
  Future<List<Product>> fetchProducts() async {
    try {
      log('Fetching products from: $baseUrl/api/products');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/products'),
        headers: {'Content-Type': 'application/json'},
      );

      log('Products API Response Status: ${response.statusCode}');
      log('Products API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        // Handle different response formats
        List<dynamic> productsData;
        if (responseData is List) {
          productsData = responseData;
        } else if (responseData is Map && responseData.containsKey('products')) {
          productsData = responseData['products'];
        } else if (responseData is Map && responseData.containsKey('data')) {
          productsData = responseData['data'];
        } else {
          log('Unknown response format, using sample data');
          return _getSampleProducts();
        }

        final products = productsData.map((json) {
          try {
            return Product.fromJson(json as Map<String, dynamic>);
          } catch (error) {
            log('Error parsing product: $error');
            return null;
          }
        }).where((product) => product != null).cast<Product>().toList();

        log('Successfully parsed ${products.length} products from API');
        return products.isEmpty ? _getSampleProducts() : products;
      } else {
        log('HTTP Error: ${response.statusCode}, using sample data');
        return _getSampleProducts();
      }
    } catch (error) {
      log('Error fetching products: $error, using sample data');
      return _getSampleProducts();
    }
  }

  // Fetch products by category
  Future<List<Product>> fetchProductsByCategory(String category) async {
    try {
      if (category == 'All') {
        return await fetchProducts();
      }

      log('Fetching products by category: $category');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/category/$category'),
        headers: {'Content-Type': 'application/json'},
      );

      log('Category API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        List<dynamic> productsData;
        if (responseData is List) {
          productsData = responseData;
        } else if (responseData is Map && responseData.containsKey('products')) {
          productsData = responseData['products'];
        } else if (responseData is Map && responseData.containsKey('data')) {
          productsData = responseData['data'];
        } else {
          // Fallback to filtering all products
          final allProducts = await fetchProducts();
          return allProducts.where((product) => 
            product.category.toLowerCase() == category.toLowerCase()).toList();
        }

        final products = productsData.map((json) {
          try {
            return Product.fromJson(json as Map<String, dynamic>);
          } catch (error) {
            log('Error parsing category product: $error');
            return null;
          }
        }).where((product) => product != null).cast<Product>().toList();

        return products;
      } else {
        // Fallback to filtering all products
        final allProducts = await fetchProducts();
        return allProducts.where((product) => 
          product.category.toLowerCase() == category.toLowerCase()).toList();
      }
    } catch (error) {
      log('Error fetching products by category: $error');
      // Fallback to filtering all products
      final allProducts = await fetchProducts();
      return allProducts.where((product) => 
        product.category.toLowerCase() == category.toLowerCase()).toList();
    }
  }

  // Fetch popular products
  Future<List<Product>> fetchPopularProducts() async {
    try {
      log('Fetching popular products');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/popular'),
        headers: {'Content-Type': 'application/json'},
      );

      log('Popular API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        List<dynamic> productsData;
        if (responseData is List) {
          productsData = responseData;
        } else if (responseData is Map && responseData.containsKey('products')) {
          productsData = responseData['products'];
        } else if (responseData is Map && responseData.containsKey('data')) {
          productsData = responseData['data'];
        } else {
          // Fallback to filtering all products
          final allProducts = await fetchProducts();
          return allProducts.where((product) => product.popular).toList();
        }

        final products = productsData.map((json) {
          try {
            return Product.fromJson(json as Map<String, dynamic>);
          } catch (error) {
            log('Error parsing popular product: $error');
            return null;
          }
        }).where((product) => product != null).cast<Product>().toList();

        return products;
      } else {
        // Fallback to filtering all products
        final allProducts = await fetchProducts();
        return allProducts.where((product) => product.popular).toList();
      }
    } catch (error) {
      log('Error fetching popular products: $error');
      // Fallback to filtering all products
      final allProducts = await fetchProducts();
      return allProducts.where((product) => product.popular).toList();
    }
  }

  // Fetch recommended products
  Future<List<Product>> fetchRecommendedProducts() async {
    try {
      log('Fetching recommended products');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/recommended'),
        headers: {'Content-Type': 'application/json'},
      );

      log('Recommended API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        List<dynamic> productsData;
        if (responseData is List) {
          productsData = responseData;
        } else if (responseData is Map && responseData.containsKey('products')) {
          productsData = responseData['products'];
        } else if (responseData is Map && responseData.containsKey('data')) {
          productsData = responseData['data'];
        } else {
          // Fallback to filtering all products
          final allProducts = await fetchProducts();
          return allProducts.where((product) => product.recommend).toList();
        }

        final products = productsData.map((json) {
          try {
            return Product.fromJson(json as Map<String, dynamic>);
          } catch (error) {
            log('Error parsing recommended product: $error');
            return null;
          }
        }).where((product) => product != null).cast<Product>().toList();

        return products;
      } else {
        // Fallback to filtering all products
        final allProducts = await fetchProducts();
        return allProducts.where((product) => product.recommend).toList();
      }
    } catch (error) {
      log('Error fetching recommended products: $error');
      // Fallback to filtering all products
      final allProducts = await fetchProducts();
      return allProducts.where((product) => product.recommend).toList();
    }
  }

  // Search products locally (since no search endpoint is provided)
  Future<List<Product>> searchProducts(String query) async {
    final allProducts = await fetchProducts();
    return allProducts.where((product) =>
        product.productName.toLowerCase().contains(query.toLowerCase()) ||
        product.category.toLowerCase().contains(query.toLowerCase()) ||
        product.subCategory.toLowerCase().contains(query.toLowerCase()) ||
        product.description.toLowerCase().contains(query.toLowerCase())).toList();
  }

  // Fetch product by ID
  Future<Product?> fetchProductById(String id) async {
    final allProducts = await fetchProducts();
    try {
      return allProducts.firstWhere((product) => product.id == id);
    } catch (e) {
      log('Product not found with ID: $id');
      return null;
    }
  }

  // Get all unique categories
  Future<List<String>> fetchCategories() async {
    final allProducts = await fetchProducts();
    final categories = allProducts.map((product) => product.category).toSet().toList();
    categories.sort();
    return categories;
  }

  // Sample products as fallback
  List<Product> _getSampleProducts() {
    log('Using sample products data');
    return [
      Product(
        id: '1',
        productName: 'iPhone 15 Pro',
        productPrice: 999.99,
        category: 'Electronics',
        subCategory: 'Smartphones',
        description: 'Latest iPhone with A17 Pro chip and titanium design. Features advanced camera system, Action Button, and USB-C connectivity.',
        images: [
          'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=500',
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=500',
        ],
        popular: true,
        recommend: true,
        quantity: 50,
      ),
      Product(
        id: '2',
        productName: 'Nike Air Max 270',
        productPrice: 150.00,
        category: 'Fashion',
        subCategory: 'Shoes',
        description: 'Comfortable running shoes with air cushioning technology. Perfect for daily wear and light exercise.',
        images: [
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
          'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=500',
        ],
        popular: true,
        recommend: false,
        quantity: 25,
      ),
      Product(
        id: '3',
        productName: 'MacBook Pro 14"',
        productPrice: 1999.99,
        category: 'Electronics',
        subCategory: 'Laptops',
        description: 'Powerful laptop with M3 chip for professionals. Features Liquid Retina XDR display and all-day battery life.',
        images: [
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=500',
          'https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=500',
        ],
        popular: false,
        recommend: true,
        quantity: 15,
      ),
      Product(
        id: '4',
        productName: 'Samsung 55" OLED TV',
        productPrice: 1299.99,
        category: 'Electronics',
        subCategory: 'TVs',
        description: '4K OLED Smart TV with HDR and smart features. Quantum Dot technology delivers vibrant colors.',
        images: [
          'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?w=500',
          'https://images.unsplash.com/photo-1461151304267-38535e780c79?w=500',
        ],
        popular: true,
        recommend: false,
        quantity: 8,
      ),
      Product(
        id: '5',
        productName: 'Adidas Hoodie',
        productPrice: 79.99,
        category: 'Fashion',
        subCategory: 'Clothing',
        description: 'Comfortable cotton hoodie with Adidas logo. Perfect for casual wear and workouts.',
        images: [
          'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=500',
          'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=500',
        ],
        popular: false,
        recommend: true,
        quantity: 35,
      ),
      Product(
        id: '6',
        productName: 'Sony WH-1000XM4',
        productPrice: 349.99,
        category: 'Electronics',
        subCategory: 'Audio',
        description: 'Premium noise-canceling wireless headphones with 30-hour battery life and touch controls.',
        images: [
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
          'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=500',
        ],
        popular: true,
        recommend: true,
        quantity: 20,
      ),
      Product(
        id: '7',
        productName: 'Dell XPS 13',
        productPrice: 1299.99,
        category: 'Electronics',
        subCategory: 'Laptops',
        description: 'Ultra-portable laptop with InfinityEdge display and long battery life. Perfect for professionals.',
        images: [
          'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=500',
          'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=500',
        ],
        popular: false,
        recommend: true,
        quantity: 12,
      ),
      Product(
        id: '8',
        productName: 'Levi\'s 501 Jeans',
        productPrice: 89.99,
        category: 'Fashion',
        subCategory: 'Clothing',
        description: 'Classic straight-fit jeans made from premium denim. Timeless style for everyday wear.',
        images: [
          'https://images.unsplash.com/photo-1542272604-787c3835535d?w=500',
          'https://images.unsplash.com/photo-1603400521630-9f2de124b33b?w=500',
        ],
        popular: true,
        recommend: false,
        quantity: 40,
      ),
    ];
  }
}
