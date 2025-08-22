import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/controllers/product_controller.dart';
import 'package:iosapp/controllers/cart_controller.dart';
import 'package:iosapp/controllers/favorites_controller.dart';
import 'package:iosapp/models/product.dart';

class ProductItemWidget extends StatefulWidget {
  final String title;
  final String productType; // 'all', 'popular', 'recommended'
  
  const ProductItemWidget({
    super.key,
    required this.title,
    this.productType = 'all',
  });

  @override
  State<ProductItemWidget> createState() => _ProductItemWidgetState();
}

class _ProductItemWidgetState extends State<ProductItemWidget> {
  final ProductController _productController = ProductController();
  final CartController _cartController = CartController();
  final FavoritesController _favoritesController = FavoritesController();
  
  List<Product> _products = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });

      List<Product> products;
      switch (widget.productType) {
        case 'popular':
          products = await _productController.fetchPopularProducts();
          break;
        case 'recommended':
          products = await _productController.fetchRecommendedProducts();
          break;
        default:
          products = await _productController.fetchProducts();
      }
      
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  void _showAddedToCartSnackBar(Product product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${product.productName} added to cart',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: Colors.white,
          onPressed: () {
            // TODO: Navigate to cart screen
          },
        ),
      ),
    );
  }

  void _showAddedToFavoritesSnackBar(Product product, bool isAdded) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isAdded ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isAdded 
                    ? '${product.productName} added to favorites'
                    : '${product.productName} removed from favorites',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: isAdded ? Colors.red : Colors.grey,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      width: 180,
      height: 320, // Fixed height to prevent overflow
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image with Favorite Button
          Stack(
            children: [
              Container(
                height: 120, // Fixed height
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  color: Colors.grey[100],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: product.images.isNotEmpty
                      ? Image.network(
                          product.images.first,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 40,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 40,
                          ),
                        ),
                ),
              ),
              
              // Favorite Button
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    _favoritesController.toggleFavorite(product);
                    _showAddedToFavoritesSnackBar(
                      product, 
                      _favoritesController.isFavorite(product.id),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: AnimatedBuilder(
                      animation: _favoritesController,
                      builder: (context, child) {
                        final isFavorite = _favoritesController.isFavorite(product.id);
                        return Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.grey,
                          size: 16, // Smaller icon
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Product Details - Using Flexible layout
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10), // Reduced padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // Important: minimize space
                children: [
                  // Product Name
                  Text(
                    product.productName,
                    style: GoogleFonts.quicksand(
                      fontSize: 13, // Slightly smaller
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 3), // Reduced spacing
                  
                  // Category
                  Text(
                    product.subCategory.isNotEmpty 
                        ? product.subCategory 
                        : product.category,
                    style: GoogleFonts.quicksand(
                      fontSize: 11, // Smaller
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 6), // Reduced spacing
                  
                  // Price - Prominently Displayed
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), // Reduced padding
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '\$${product.productPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.quicksand(
                        fontSize: 15, // Slightly smaller
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 6), // Reduced spacing
                  
                  // Stock Status - Simplified
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: product.quantity > 0 
                          ? Colors.green[100] 
                          : Colors.red[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product.quantity > 0 
                          ? 'In Stock' 
                          : 'Out of Stock',
                      style: GoogleFonts.quicksand(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: product.quantity > 0 
                            ? Colors.green[700] 
                            : Colors.red[700],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 4), // Reduced spacing
                  
                  // Badges for popular/recommended - Simplified
                  if (product.popular || product.recommend)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (product.popular)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Popular',
                                style: GoogleFonts.quicksand(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.orange[700],
                                ),
                              ),
                            ),
                          if (product.recommend)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.purple[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Recommended',
                                style: GoogleFonts.quicksand(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.purple[700],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  
                  const Spacer(), // This will push the button to the bottom
                  
                  // Add to Cart Button - Simplified
                  SizedBox(
                    width: double.infinity,
                    height: 32, // Fixed height
                    child: AnimatedBuilder(
                      animation: _cartController,
                      builder: (context, child) {
                        final isInCart = _cartController.isInCart(product.id);
                        final quantityInCart = _cartController.getQuantityInCart(product.id);
                        
                        return isInCart
                            ? Container(
                                decoration: BoxDecoration(
                                  color: Colors.green[100],
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.green[300]!),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: 32,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          if (quantityInCart > 1) {
                                            _cartController.updateQuantity(
                                              product.id, 
                                              quantityInCart - 1,
                                            );
                                          } else {
                                            _cartController.removeFromCart(product.id);
                                          }
                                        },
                                        icon: Icon(
                                          quantityInCart > 1 ? Icons.remove : Icons.delete,
                                          color: Colors.green[700],
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '$quantityInCart',
                                      style: GoogleFonts.quicksand(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 32,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: product.quantity > quantityInCart
                                            ? () {
                                                _cartController.updateQuantity(
                                                  product.id, 
                                                  quantityInCart + 1,
                                                );
                                              }
                                            : null,
                                        icon: Icon(
                                          Icons.add,
                                          color: product.quantity > quantityInCart
                                              ? Colors.green[700]
                                              : Colors.grey,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ElevatedButton(
                                onPressed: product.quantity > 0
                                    ? () {
                                        _cartController.addToCart(product);
                                        _showAddedToCartSnackBar(product);
                                      }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: product.quantity > 0 
                                      ? Colors.blue[600]
                                      : Colors.grey[400],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  minimumSize: const Size(double.infinity, 32),
                                ),
                                child: Text(
                                  product.quantity > 0 ? 'Add to Cart' : 'Out of Stock',
                                  style: GoogleFonts.quicksand(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // TODO: Navigate to all products screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('View all ${widget.title.toLowerCase()}'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Text(
                    'View All',
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Products List - Fixed height
          SizedBox(
            height: 330, // Fixed height to accommodate all content
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  )
                : _error.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Failed to load products',
                              style: GoogleFonts.quicksand(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _fetchProducts,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _products.isEmpty
                        ? Center(
                            child: Text(
                              'No products available',
                              style: GoogleFonts.quicksand(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _products.length > 10 ? 10 : _products.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  // TODO: Navigate to product details
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('View details: ${_products[index].productName}'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: _buildProductCard(_products[index]),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
