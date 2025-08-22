// API Configuration
// Update this file with your actual API details

class ApiConfig {
  // ========== API URL CONFIGURED ==========
  // Note: For Android emulator, use 10.0.2.2 instead of localhost
  static const String baseUrl = 'http://10.0.2.2:3000'; 
  
  // Alternative configurations:
  // For actual device: static const String baseUrl = 'http://YOUR_COMPUTER_IP:3000';
  // For localhost: static const String baseUrl = 'http://localhost:3000';
  // For web/iOS: static const String baseUrl = 'http://localhost:3000';
  
  // ========== API ENDPOINTS (DO NOT CHANGE) ==========
  // Authentication
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  
  // Banners
  static const String banners = '/api/banners';
  
  // Categories
  static const String categories = '/api/categories';
  
  // Subcategories
  static const String subcategories = '/api/subcategories';
  
  // Products
  static const String products = '/api/products';
  static const String productsTest = '/api/products/test';
  static const String productsPopular = '/api/products/popular';
  static const String productsRecommended = '/api/products/recommended';
  static String productsByCategory(String category) => '/api/products/category/$category';
  
  // ========== REQUEST HEADERS ==========
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> getAuthHeaders(String? token) {
    final authHeaders = Map<String, String>.from(headers);
    if (token != null) {
      authHeaders['Authorization'] = 'Bearer $token';
    }
    return authHeaders;
  }
}
