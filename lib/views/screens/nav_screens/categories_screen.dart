import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/controllers/cart_controller.dart';
import 'package:iosapp/controllers/favorites_controller.dart';
import 'package:iosapp/services/api_service.dart';
import 'package:iosapp/utils/pagination_helper.dart';
import 'package:iosapp/models/category.dart';
import 'package:iosapp/models/product.dart';

class CategoriesScreen extends StatefulWidget {
  final CartController cartController;
  final FavoritesController favoritesController;

  const CategoriesScreen({
    super.key,
    required this.cartController,
    required this.favoritesController,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category> categories = [];
  Map<String, List<Product>> categoryProductsMap = {}; // Map to store products by category
  List<Product> categoryProducts = []; // For single category view
  bool isLoadingCategories = true;
  bool isLoadingProducts = false;
  String? selectedCategoryId;
  bool showAllCategories = true; // New flag to toggle between views
  
  // Pagination helper for products
  late PaginationHelper<Product> _productsPagination;

  @override
  void initState() {
    super.initState();
    
    // Initialize pagination helper
    _productsPagination = PaginationHelper<Product>(
      fetchData: (page, limit) => ApiService.getAllProducts(page: page, limit: limit),
      itemsPerPage: 20,
    );
    
    _loadCategories();
    _loadAllCategoriesWithProducts(); // Load all categories with their products
  }

  Future<void> _loadCategories() async {
    try {
      final fetchedCategories = await ApiService.getCategories();
      setState(() {
        categories = fetchedCategories;
        isLoadingCategories = false;
      });
    } catch (e) {
      setState(() {
        isLoadingCategories = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading categories: $e')),
      );
    }
  }

  Future<void> _loadAllCategoriesWithProducts() async {
    try {
      setState(() {
        isLoadingProducts = true;
      });

      // Load all categories and their products
      final fetchedCategories = await ApiService.getCategories();
      Map<String, List<Product>> productsMap = {};

      // For each category, fetch its products
      for (Category category in fetchedCategories) {
        try {
          final products = await ApiService.getProductsByCategory(category.id, page: 1, limit: 10);
          if (products.isNotEmpty) {
            productsMap[category.id] = products;
          }
        } catch (e) {
          print('Error loading products for category ${category.name}: $e');
          // Continue with other categories even if one fails
        }
      }

      setState(() {
        categoryProductsMap = productsMap;
        isLoadingProducts = false;
      });
    } catch (e) {
      setState(() {
        isLoadingProducts = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading category products: $e')),
      );
    }
  }

  Future<void> _loadCategoryProducts(String categoryId) async {
    setState(() {
      isLoadingProducts = true;
      selectedCategoryId = categoryId;
      showAllCategories = false; // Switch to single category view
    });

    try {
      // Reset pagination for new category
      _productsPagination = PaginationHelper<Product>(
        fetchData: (page, limit) => ApiService.getProductsByCategory(categoryId, page: page, limit: limit),
        itemsPerPage: 20,
      );
      
      await _productsPagination.loadFirstPage();
      
      setState(() {
        categoryProducts = _productsPagination.items;
        isLoadingProducts = false;
      });
    } catch (e) {
      setState(() {
        isLoadingProducts = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading products: $e')),
      );
    }
  }

  // Method to go back to all categories view
  void _showAllCategories() {
    setState(() {
      showAllCategories = true;
      selectedCategoryId = null;
    });
  }

  Future<void> _loadMoreProducts() async {
    if (!_productsPagination.hasMore || _productsPagination.isLoading) return;
    
    await _productsPagination.loadNextPage();
    setState(() {
      categoryProducts = _productsPagination.items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          showAllCategories ? 'Categories' : _getCategoryName(selectedCategoryId),
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
        leading: showAllCategories 
            ? null 
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: _showAllCategories,
              ),
        actions: [
          if (showAllCategories) 
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadAllCategoriesWithProducts,
            ),
        ],
      ),
      body: showAllCategories ? _buildAllCategoriesView() : _buildSingleCategoryView(),
    );
  }

  String _getCategoryName(String? categoryId) {
    if (categoryId == null) return 'Category';
    final category = categories.firstWhere(
      (cat) => cat.id == categoryId,
      orElse: () => Category(id: '', name: 'Category', image: '', description: ''),
    );
    return category.name;
  }

  // Build view showing all categories with their products
  Widget _buildAllCategoriesView() {
    if (isLoadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No categories found',
              style: GoogleFonts.roboto(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return isLoadingProducts
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final products = categoryProductsMap[category.id] ?? [];
              
              return _buildCategorySection(category, products);
            },
          );
  }

  // Build single category view (existing functionality)
  Widget _buildSingleCategoryView() {
    return Row(
        children: [
          // Categories Sidebar
          Container(
            width: 120,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(
                right: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: isLoadingCategories
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selectedCategoryId == category.id;
                      
                      return GestureDetector(
                        onTap: () => _loadCategoryProducts(category.id),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.orange[50] : Colors.transparent,
                            border: Border(
                              left: BorderSide(
                                color: isSelected ? Colors.orange : Colors.transparent,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    category.image ?? '',
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.category),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  category.name,
                                  style: GoogleFonts.roboto(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                    color: isSelected ? Colors.orange : Colors.black,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          // Products Grid
          Expanded(
            child: selectedCategoryId == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select a category',
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Choose from the categories on the left to view products',
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : isLoadingProducts
                    ? const Center(child: CircularProgressIndicator())
                    : categoryProducts.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No products found',
                                  style: GoogleFonts.roboto(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              Expanded(
                                child: GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.7,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                  ),
                                  itemCount: categoryProducts.length,
                                  itemBuilder: (context, index) {
                                    final product = categoryProducts[index];
                                    return _buildProductCard(product);
                                  },
                                ),
                              ),
                              // Load more button
                              if (_productsPagination.hasMore)
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: _productsPagination.isLoading
                                      ? const CircularProgressIndicator()
                                      : ElevatedButton.icon(
                                          onPressed: _loadMoreProducts,
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Load More Products'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                          ),
                                        ),
                                ),
                            ],
                          ),
          ),
        ],
      );
  }

  // Build a section for each category with its products
  Widget _buildCategorySection(Category category, List<Product> products) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Header
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  category.image ?? '',
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 40,
                    height: 40,
                    color: Colors.grey[200],
                    child: const Icon(Icons.category, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: GoogleFonts.roboto(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (category.description != null && category.description!.isNotEmpty)
                      Text(
                        category.description!,
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _loadCategoryProducts(category.id),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: GoogleFonts.roboto(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.orange),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Products List
          if (products.isEmpty)
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 32, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'No products available',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 160,
                    margin: const EdgeInsets.only(right: 12),
                    child: _buildCompactProductCard(products[index]),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // Compact product card for category sections
  Widget _buildCompactProductCard(Product product) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                product.images.isNotEmpty ? product.images.first : '',
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported, size: 40),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    product.productName,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.productPrice.toStringAsFixed(2)}',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      Icon(Icons.add_shopping_cart, size: 16, color: Colors.grey[600]),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(
                    product.images.isNotEmpty ? product.images.first : '',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (widget.favoritesController.isFavorite(product)) {
                          widget.favoritesController.removeFromFavorites(product);
                        } else {
                          widget.favoritesController.addToFavorites(product);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.favoritesController.isFavorite(product)
                            ? Icons.favorite
                            : Icons.favorite_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    style: GoogleFonts.roboto(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${product.productPrice.toStringAsFixed(2)}',
                    style: GoogleFonts.roboto(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          widget.cartController.addToCart(product);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.productName} added to cart'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.cartController.isInCart(product)
                            ? Colors.grey
                            : Colors.orange,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        widget.cartController.isInCart(product)
                            ? 'In Cart'
                            : 'Add to Cart',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
}
