#!/bin/bash

# Database Connection Test Script
# Run this to verify your API endpoints are working

echo "🔍 Testing Database API Endpoints..."
echo "=================================="

# Test Banner API
echo "📸 Testing Banner API..."
curl -s -o /dev/null -w "Banners: %{http_code}\n" http://localhost:3000/api/banners

# Test Category API  
echo "📂 Testing Category API..."
curl -s -o /dev/null -w "Categories: %{http_code}\n" http://localhost:3000/api/categories

# Test Product API
echo "📦 Testing Product API..."
curl -s -o /dev/null -w "Products: %{http_code}\n" http://localhost:3000/api/products

# Test Popular Products
echo "⭐ Testing Popular Products API..."
curl -s -o /dev/null -w "Popular Products: %{http_code}\n" http://localhost:3000/api/products/popular

# Test Recommended Products
echo "👍 Testing Recommended Products API..."
curl -s -o /dev/null -w "Recommended Products: %{http_code}\n" http://localhost:3000/api/products/recommended

echo "=================================="
echo "✅ Status codes: 200 = Success, 404 = Not Found, 500 = Server Error"
echo ""
echo "💡 Next steps:"
echo "1. Ensure your server is running on port 3000"
echo "2. Make sure all endpoints return JSON data"
echo "3. Run 'flutter run' to start your app"
