# � API Integration Guide - Amazon-Style Shopping App

## ✅ Current Status
Your Flutter app has been successfully transformed into an Amazon-like shopping experience with:
- ✅ Bottom navigation with 4 main screens
- ✅ Amazon-style orange theme and UI
- ✅ PageView banner carousel
- ✅ Professional categories and account screens
- ✅ Complete API service with all your endpoints
- ✅ App is running successfully on emulator

## 🔧 Next Steps to Connect Live Database

### 1. Update API Configuration
Open `lib/config/api_config.dart` and replace the placeholder URL:

```dart
// CHANGE THIS LINE:
static const String baseUrl = 'https://your-api-domain.com';

// TO YOUR ACTUAL API URL:
static const String baseUrl = 'https://yourdomain.com';
// or
static const String baseUrl = 'http://your-server-ip:port';
```

### 2. Verify API Endpoints
Your API service includes all these endpoints:

#### Authentication
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login

#### Banners
- `GET /api/banners` - Get all banners
- `POST /api/banners` - Create banner (admin)

#### Categories
- `GET /api/categories` - Get all categories
- `POST /api/categories` - Create category (admin)

#### Subcategories
- `GET /api/subcategories` - Get all subcategories
- `GET /api/subcategories/category/{categoryId}` - Get by category
- `POST /api/subcategories` - Create subcategory (admin)

#### Products
- `GET /api/products/test` - Test products
- `GET /api/products/popular` - Popular products
- `GET /api/products/recommended` - Recommended products
- `GET /api/products/category/{categoryId}` - Products by category
- `POST /api/products` - Create product (admin)

### 3. Test API Connection
To test if your API is working:

1. Make sure your server is running
2. Update the `baseUrl` in `lib/config/api_config.dart`
3. Hot reload the app (`r` in terminal)
4. Check if banners and categories load on the home screen

### 4. Debug API Issues
If you encounter issues:

1. **Check server logs** - Look for incoming requests
2. **Verify CORS settings** - Your server should allow requests from the app
3. **Check network connectivity** - Ensure the device/emulator can reach your server
4. **Review API responses** - Make sure they match the expected format

### 5. Model Adjustments (if needed)
If your API returns different data structures, you may need to adjust these model files:
- `lib/models/app_banner.dart`
- `lib/models/category.dart`
- `lib/models/product.dart`
- `lib/models/cart_item.dart`

## 📱 App Features Ready
Your app now includes:

### Home Screen
- Amazon-style app bar with search
- Auto-scrolling banner carousel
- Categories grid
- Popular products section

### Categories Screen
- Sidebar navigation
- Subcategories display
- Professional Material Design 3 styling

### Search Screen
- Search functionality ready for product search API
- Results display with product cards

### Account Screen
- User profile section
- Order history
- Settings and help sections
- Logout functionality

## 🎯 Quick Start Checklist
- [ ] Update `baseUrl` in `lib/config/api_config.dart`
- [ ] Ensure your server is running and accessible
- [ ] Hot reload the app
- [ ] Verify banners and categories load
- [ ] Test user registration/login flows
- [ ] Check product displays in categories

## 🔍 Troubleshooting
If something doesn't work:
1. Check Flutter console for error messages
2. Verify your server is responding to API calls
3. Ensure proper CORS configuration on your server
4. Check that all required fields match between app models and API responses

Your Amazon-style shopping app is ready to connect to your live database! 🎉

```dart
class ApiConfig {
  // ========== UPDATE THIS WITH YOUR ACTUAL API URL ==========
  static const String baseUrl = 'https://your-actual-api-domain.com'; 
  
  // Examples:
  // static const String baseUrl = 'https://api.mystore.com';
  // static const String baseUrl = 'http://localhost:3000';
  // static const String baseUrl = 'https://myapi.herokuapp.com';
```

### Step 2: Test Your API
The app includes a test endpoint call. Make sure your API is running and accessible.

### Step 3: Run the App
```bash
flutter run
```

## 📱 App Features Using Your API

### 🏠 **Home Screen**
- **Banner Carousel**: Fetches from `GET /api/banners`
- **Categories**: Fetches from `GET /api/categories`
- **Popular Products**: Fetches from `GET /api/products/popular`
- **Recommended Products**: Fetches from `GET /api/products/recommended`

### 📂 **Categories Screen**
- **Category Sidebar**: Fetches from `GET /api/categories`
- **Products by Category**: Fetches from `GET /api/products/category/:category`

### 🔍 **Search Screen**
- **All Products**: Fetches from `GET /api/products`
- **Real-time Search**: Filters products locally

### 👤 **Account Screen**
- **Login/Register**: Uses `POST /api/auth/login` and `POST /api/auth/register`

## 📊 Expected API Response Formats

### Banners Response
```json
[
  {
    "id": "string",
    "title": "string",
    "imageUrl": "string",
    "description": "string"
  }
]
```

### Categories Response
```json
[
  {
    "id": "string",
    "name": "string",
    "image": "string",
    "description": "string"
  }
]
```

### Products Response
```json
[
  {
    "id": "string",
    "productName": "string",
    "productPrice": 0.0,
    "description": "string",
    "images": ["string"],
    "categoryId": "string",
    "isActive": true
  }
]
```

### Authentication Response
```json
{
  "token": "string",
  "user": {
    "id": "string",
    "name": "string",
    "email": "string"
  }
}
```

## 🔧 Customization

### Adding New Endpoints
1. Add the endpoint path to `lib/config/api_config.dart`
2. Add the method to `lib/services/api_service.dart`
3. Use the method in your screens

### Modifying Data Models
Update the model files in `lib/models/` to match your API response structure:
- `lib/models/product.dart`
- `lib/models/banner.dart`
- `lib/models/category.dart`

## 📝 API Error Handling

The app includes comprehensive error handling:
- Network connection errors
- HTTP status code errors
- JSON parsing errors
- User-friendly error messages

## 🔒 Authentication

If your API requires authentication:
1. Login/Register endpoints return a token
2. Token is automatically added to subsequent requests
3. Logout clears the stored token

## 🧪 Testing Your API

You can test individual endpoints using the test functions in the API service. The app will show loading states and error messages if there are issues.

## 📞 Support

If you encounter any issues:
1. Check your API URL in `api_config.dart`
2. Verify your API is running and accessible
3. Check the Flutter console for detailed error messages
4. Ensure your API response format matches the expected structure

---

**🎉 Your shopping app is now ready to connect to your live database!**

Just update the `baseUrl` in `api_config.dart` with your actual API domain and you're good to go! 🚀
