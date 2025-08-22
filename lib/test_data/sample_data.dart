// Sample data to test your API endpoints and demonstrate the display
// This shows the exact structure your API should return

import '../models/app_banner.dart';
import '../models/category.dart';
import '../models/product.dart';

class SampleData {
  // Sample banners for GET /api/banners
  static List<AppBanner> sampleBanners = [
    AppBanner(
      id: '1',
      title: 'Summer Sale',
      description: 'Up to 50% off on all items',
      imageUrl: 'https://example.com/banner1.jpg',
      link: '/products/sale',
      isActive: true,
    ),
    AppBanner(
      id: '2', 
      title: 'New Collection',
      description: 'Check out our latest arrivals',
      imageUrl: 'https://example.com/banner2.jpg',
      link: '/products/new',
      isActive: true,
    ),
    AppBanner(
      id: '3',
      title: 'Electronics Deal',
      description: 'Best prices on electronics',
      imageUrl: 'https://example.com/banner3.jpg', 
      link: '/products/electronics',
      isActive: true,
    ),
  ];

  // Sample categories for GET /api/categories
  static List<Category> sampleCategories = [
    Category(
      id: '1',
      name: 'Electronics',
      description: 'Phones, laptops, and gadgets',
      imageUrl: 'https://example.com/electronics.jpg',
      isActive: true,
    ),
    Category(
      id: '2',
      name: 'Fashion',
      description: 'Clothing and accessories',
      imageUrl: 'https://example.com/fashion.jpg',
      isActive: true,
    ),
    Category(
      id: '3',
      name: 'Home & Garden',
      description: 'Furniture and home decor',
      imageUrl: 'https://example.com/home.jpg',
      isActive: true,
    ),
    Category(
      id: '4',
      name: 'Sports',
      description: 'Sports equipment and gear',
      imageUrl: 'https://example.com/sports.jpg',
      isActive: true,
    ),
    Category(
      id: '5',
      name: 'Books',
      description: 'Books and educational materials',
      imageUrl: 'https://example.com/books.jpg',
      isActive: true,
    ),
  ];

  // Sample products for GET /api/products
  static List<Product> sampleProducts = [
    Product(
      id: '1',
      title: 'iPhone 15 Pro',
      description: 'Latest iPhone with Pro camera system',
      price: 999.99,
      imageUrls: [
        'https://example.com/iphone1.jpg',
        'https://example.com/iphone2.jpg',
      ],
      category: 'Electronics',
      isPopular: true,
      isRecommended: true,
      rating: 4.8,
      reviewCount: 1250,
      inStock: true,
      stockQuantity: 50,
    ),
    Product(
      id: '2',
      title: 'Samsung Galaxy S24',
      description: 'Flagship Android phone with AI features',
      price: 849.99,
      imageUrls: [
        'https://example.com/samsung1.jpg',
        'https://example.com/samsung2.jpg',
      ],
      category: 'Electronics',
      isPopular: true,
      isRecommended: false,
      rating: 4.6,
      reviewCount: 980,
      inStock: true,
      stockQuantity: 30,
    ),
    Product(
      id: '3',
      title: 'Nike Air Max',
      description: 'Comfortable running shoes',
      price: 129.99,
      imageUrls: [
        'https://example.com/nike1.jpg',
        'https://example.com/nike2.jpg',
      ],
      category: 'Sports',
      isPopular: false,
      isRecommended: true,
      rating: 4.5,
      reviewCount: 456,
      inStock: true,
      stockQuantity: 100,
    ),
  ];
}

// This is what your API endpoints should return:

/* 
GET /api/banners should return:
{
  "banners": [
    {
      "id": "1",
      "title": "Summer Sale",
      "description": "Up to 50% off on all items", 
      "imageUrl": "https://yourdomain.com/images/banner1.jpg",
      "link": "/products/sale",
      "isActive": true
    }
  ]
}

GET /api/categories should return:
{
  "categories": [
    {
      "id": "1",
      "name": "Electronics",
      "description": "Phones, laptops, and gadgets",
      "imageUrl": "https://yourdomain.com/images/electronics.jpg", 
      "isActive": true
    }
  ]
}

GET /api/products should return:
{
  "products": [
    {
      "id": "1",
      "title": "iPhone 15 Pro",
      "description": "Latest iPhone with Pro camera system",
      "price": 999.99,
      "imageUrls": [
        "https://yourdomain.com/images/iphone1.jpg",
        "https://yourdomain.com/images/iphone2.jpg"
      ],
      "category": "Electronics",
      "isPopular": true,
      "isRecommended": true,
      "rating": 4.8,
      "reviewCount": 1250,
      "inStock": true,
      "stockQuantity": 50
    }
  ]
}
*/
