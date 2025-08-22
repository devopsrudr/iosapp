import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/controllers/favorites_controller.dart';
import 'package:iosapp/controllers/cart_controller.dart';
import 'package:iosapp/models/favorite_item.dart';
import 'package:iosapp/models/product.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesController _favoritesController = FavoritesController();
  final CartController _cartController = CartController();
  
  final String _sortBy = 'newest';
  final bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    print('Favorites Screen initialized');
    print('Current favorites count: ${_favoritesController.favoritesCount}');
  }

  void _showRemoveConfirmation(FavoriteItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'Remove from Favorites',
            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to remove "${item.product.productName}" from your favorites?',
            style: GoogleFonts.quicksand(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.quicksand(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                _favoritesController.removeFromFavorites(item.product.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.product.productName} removed from favorites'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              child: Text(
                'Remove',
                style: GoogleFonts.quicksand(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _addToCartWithFeedback(Product product) {
    _cartController.addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${product.productName} added to cart'),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.only(bottom: 80), // Add margin to avoid overlap
      ),
    );
  }

  List<FavoriteItem> _getSortedFavorites() {
    List<FavoriteItem> favorites = List.from(_favoritesController.favoriteItems);
    
    switch (_sortBy) {
      case 'oldest':
        favorites.sort((a, b) => a.addedAt.compareTo(b.addedAt));
        break;
      case 'price_low':
        favorites.sort((a, b) => a.product.productPrice.compareTo(b.product.productPrice));
        break;
      case 'price_high':
        favorites.sort((a, b) => b.product.productPrice.compareTo(a.product.productPrice));
        break;
      case 'name':
        favorites.sort((a, b) => a.product.productName.compareTo(b.product.productName));
        break;
      case 'newest':
      default:
        favorites.sort((a, b) => b.addedAt.compareTo(a.addedAt));
        break;
    }
    
    return favorites;
  }

  Widget _buildFavoriteCard(FavoriteItem item) {
    final product = item.product;
    
    return Container(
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
        mainAxisSize: MainAxisSize.min, // Important: Use minimum space
        children: [
          // Product Image
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Container(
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
                                child: Icon(Icons.image_not_supported, color: Colors.grey),
                              );
                            },
                          )
                        : const Center(
                            child: Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                          ),
                  ),
                ),
                // Remove button
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _showRemoveConfirmation(item),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.red,
                        size: 14, // Smaller icon
                      ),
                    ),
                  ),
                ),
                // Favorite indicator
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Product Details - Fixed height section
          Container(
            height: 120, // Fixed height to prevent overflow
            padding: const EdgeInsets.all(10), // Reduced padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Product Name
                Text(
                  product.productName,
                  style: GoogleFonts.quicksand(
                    fontSize: 12, // Smaller font
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3), // Reduced spacing
                
                // Category
                Text(
                  product.category,
                  style: GoogleFonts.quicksand(
                    fontSize: 10, // Smaller font
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6), // Reduced spacing
                
                // Price
                Text(
                  '\$${product.productPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.quicksand(
                    fontSize: 14, // Smaller font
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[700],
                  ),
                ),
                
                const Spacer(), // Push button to bottom
                
                // Add to Cart Button - Fixed height
                SizedBox(
                  width: double.infinity,
                  height: 28, // Fixed button height
                  child: ElevatedButton(
                    onPressed: product.quantity > 0
                        ? () => _addToCartWithFeedback(product)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: product.quantity > 0 
                          ? Colors.purple[600]
                          : Colors.grey[400],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      product.quantity > 0 ? 'Add to Cart' : 'Out of Stock',
                      style: GoogleFonts.quicksand(
                        fontSize: 10, // Smaller font
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFavorites() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'No Favorites Yet',
              style: GoogleFonts.quicksand(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start adding products to your favorites\nby tapping the ❤️ icon on products',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontSize: 16,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                // Switch to home tab (index 0)
                if (context.findAncestorStateOfType<State>() != null) {
                  // You can implement tab switching here if needed
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.shopping_bag),
              label: Text(
                'Browse Products',
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'My Favorites',
          style: GoogleFonts.quicksand(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.purple[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          AnimatedBuilder(
            animation: _favoritesController,
            builder: (context, child) {
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_favoritesController.favoritesCount} items',
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _favoritesController,
        builder: (context, child) {
          final sortedFavorites = _getSortedFavorites();
          
          print('Building favorites screen with ${sortedFavorites.length} items');
          
          if (sortedFavorites.isEmpty) {
            return _buildEmptyFavorites();
          }
          
          return Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.65, // Adjusted ratio to prevent overflow
              ),
              itemCount: sortedFavorites.length,
              itemBuilder: (context, index) {
                return _buildFavoriteCard(sortedFavorites[index]);
              },
            ),
          );
        },
      ),
    );
  }
}