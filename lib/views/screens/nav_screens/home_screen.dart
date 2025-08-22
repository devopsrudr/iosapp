import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/services/api_service.dart'; // Using real API service now
import 'package:iosapp/utils/pagination_helper.dart'; // Import pagination helper
import 'package:iosapp/models/product.dart';
import 'package:iosapp/models/banner.dart';
import 'package:iosapp/models/category.dart';
import 'package:iosapp/controllers/cart_controller.dart';
import 'package:iosapp/controllers/favorites_controller.dart';
import 'package:iosapp/views/screens/search_screen.dart';
import 'dart:async'; // Import for Timer

class HomeScreen extends StatefulWidget {
  final CartController? cartController;
  final FavoritesController? favoritesController;
  
  const HomeScreen({
    super.key,
    this.cartController,
    this.favoritesController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final CartController _cartController;
  late final FavoritesController _favoritesController;
  
  List<AppBanner> _banners = [];
  List<Category> _categories = [];
  List<Product> _popularProducts = [];
  List<Product> _recommendedProducts = [];
  List<Product> _allProducts = [];
  
  // Pagination helpers
  late final PaginationHelper<Product> _popularPagination;
  late final PaginationHelper<Product> _recommendedPagination;
  late final PaginationHelper<Product> _allProductsPagination;
  
  // Banner auto-slide variables
  late PageController _bannerPageController;
  Timer? _autoSlideTimer;
  int _currentBannerIndex = 0;
  
  bool _isLoading = true;
  String _error = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _cartController = widget.cartController ?? CartController();
    _favoritesController = widget.favoritesController ?? FavoritesController();
    
    // Initialize banner page controller
    _bannerPageController = PageController(viewportFraction: 0.9);
    
    // Initialize pagination helpers
    _popularPagination = PaginationHelper<Product>(
      fetchData: (page, limit) => ApiService.getPopularProducts(page: page, limit: limit),
      itemsPerPage: 10,
    );
    
    _recommendedPagination = PaginationHelper<Product>(
      fetchData: (page, limit) => ApiService.getRecommendedProducts(page: page, limit: limit),
      itemsPerPage: 10,
    );
    
    _allProductsPagination = PaginationHelper<Product>(
      fetchData: (page, limit) => ApiService.getAllProducts(page: page, limit: limit),
      itemsPerPage: 20,
    );
    
    _loadData();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  // Start auto-slide timer for banners
  void _startAutoSlide() {
    if (_banners.length <= 1) return;
    
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_banners.isEmpty) return;
      
      _currentBannerIndex = (_currentBannerIndex + 1) % _banners.length;
      
      if (_bannerPageController.hasClients) {
        _bannerPageController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // Stop auto-slide timer
  void _stopAutoSlide() {
    _autoSlideTimer?.cancel();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });

      // Load banners and categories (non-paginated)
      final results = await Future.wait<dynamic>([
        ApiService.getBanners().catchError((e) => <AppBanner>[]),
        ApiService.getCategories().catchError((e) => <Category>[]),
      ]);

      // Load paginated data
      await Future.wait([
        _popularPagination.loadFirstPage(),
        _recommendedPagination.loadFirstPage(),
        _allProductsPagination.loadFirstPage(),
      ]);

      setState(() {
        _banners = results[0] as List<AppBanner>;
        _categories = results[1] as List<Category>;
        _popularProducts = _popularPagination.items;
        _recommendedProducts = _recommendedPagination.items;
        _allProducts = _allProductsPagination.items;
        _isLoading = false;
      });

      // Start auto-slide after banners are loaded
      if (_banners.isNotEmpty) {
        _startAutoSlide();
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadProductsByCategory(String category) async {
    if (category == 'All') {
      _loadData();
      return;
    }

    try {
      setState(() => _isLoading = true);
      
      // Reset pagination for category-specific products
      _allProductsPagination = PaginationHelper<Product>(
        fetchData: (page, limit) => ApiService.getProductsByCategory(category, page: page, limit: limit),
        itemsPerPage: 20,
      );
      
      await _allProductsPagination.loadFirstPage();
      
      setState(() {
        _allProducts = _allProductsPagination.items;
        _selectedCategory = category;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load products: $e';
        _isLoading = false;
      });
    }
  }

  // Methods to load more paginated data
  Future<void> _loadMorePopularProducts() async {
    if (!_popularPagination.hasMore || _popularPagination.isLoading) return;
    
    await _popularPagination.loadNextPage();
    setState(() {
      _popularProducts = _popularPagination.items;
    });
  }

  Future<void> _loadMoreRecommendedProducts() async {
    if (!_recommendedPagination.hasMore || _recommendedPagination.isLoading) return;
    
    await _recommendedPagination.loadNextPage();
    setState(() {
      _recommendedProducts = _recommendedPagination.items;
    });
  }

  Future<void> _loadMoreAllProducts() async {
    if (!_allProductsPagination.hasMore || _allProductsPagination.isLoading) return;
    
    await _allProductsPagination.loadNextPage();
    setState(() {
      _allProducts = _allProductsPagination.items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? _buildErrorWidget()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: CustomScrollView(
                    slivers: [
                      _buildAppBar(),
                      _buildBannerSection(),
                      _buildBannerIndicators(),
                      _buildCategoriesSection(),
                      _buildPopularSection(),
                      _buildRecommendedSection(),
                      _buildAllProductsSection(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Oops! Something went wrong',
            style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            _error,
            style: GoogleFonts.roboto(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange[600]!, Colors.orange[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Text(
                        'Shopping',
                        style: GoogleFonts.roboto(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                        onPressed: () {
                          // TODO: Implement notifications
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Icon(Icons.search, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SearchScreen(
                                    cartController: widget.cartController!,
                                    favoritesController: widget.favoritesController!,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Search products...',
                                style: GoogleFonts.roboto(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.orange[100],
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(8),
                              bottomRight: Radius.circular(8),
                            ),
                          ),
                          child: Icon(Icons.camera_alt, color: Colors.orange[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerSection() {
    if (_banners.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        height: 200,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: GestureDetector(
          onPanStart: (_) => _stopAutoSlide(), // Stop auto-slide when user starts swiping
          onPanEnd: (_) => Future.delayed(const Duration(seconds: 3), _startAutoSlide), // Resume after 3 seconds
          child: PageView.builder(
            itemCount: _banners.length,
            controller: _bannerPageController,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                    Image.network(
                      banner.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.orange[300]!, Colors.orange[500]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported, 
                                 size: 64, 
                                 color: Colors.white),
                            const SizedBox(height: 12),
                            Text(
                              'Featured Banner',
                              style: GoogleFonts.roboto(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            banner.title,
                            style: GoogleFonts.roboto(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  offset: const Offset(1, 1),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Shop Now',
                              style: GoogleFonts.roboto(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        ), // Close GestureDetector
      ),
    );
  }

  // Add page indicator dots
  Widget _buildBannerIndicators() {
    if (_banners.length <= 1) return const SizedBox.shrink();
    
    return SliverToBoxAdapter(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_banners.length, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            height: 8,
            width: _currentBannerIndex == index ? 24 : 8,
            decoration: BoxDecoration(
              color: _currentBannerIndex == index 
                  ? Colors.orange 
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCategoriesSection() {
    if (_categories.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Categories',
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length + 1, // +1 for "All" category
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildCategoryItem(
                    'All',
                    Icons.apps,
                    _selectedCategory == 'All',
                    () => _loadProductsByCategory('All'),
                  );
                }
                
                final category = _categories[index - 1];
                return _buildCategoryItem(
                  category.name,
                  _getCategoryIcon(category.name),
                  _selectedCategory == category.name,
                  () => _loadProductsByCategory(category.name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String name, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.blue,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: GoogleFonts.roboto(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularSection() {
    if (_popularProducts.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Popular Products',
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to see all popular products
                  },
                  child: const Text('See All'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 270, // Increased height to prevent overflow
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _popularProducts.length + (_popularPagination.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _popularProducts.length) {
                  // Load more indicator
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Center(
                      child: _popularPagination.isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton.icon(
                              onPressed: _loadMorePopularProducts,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Load More'),
                            ),
                    ),
                  );
                }
                return _buildProductCard(_popularProducts[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedSection() {
    if (_recommendedProducts.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recommended for You',
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to see all recommended products
                  },
                  child: const Text('See All'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 270, // Increased height to prevent overflow
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _recommendedProducts.length + (_recommendedPagination.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _recommendedProducts.length) {
                  // Load more indicator
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Center(
                      child: _recommendedPagination.isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton.icon(
                              onPressed: _loadMoreRecommendedProducts,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Load More'),
                            ),
                    ),
                  );
                }
                return _buildProductCard(_recommendedProducts[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllProductsSection() {
    if (_allProducts.isEmpty && !_allProductsPagination.isLoading) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _selectedCategory == 'All' ? 'All Products' : '$_selectedCategory Products',
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _allProducts.length,
            itemBuilder: (context, index) {
              return _buildProductCard(_allProducts[index]);
            },
          ),
          // Load more button for all products
          if (_allProductsPagination.hasMore)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: _allProductsPagination.isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        onPressed: _loadMoreAllProducts,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Load More Products'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
              ),
            ),
          const SizedBox(height: 100), // Space for floating action buttons
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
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
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 64),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_favoritesController.isFavorite(product)) {
                          _favoritesController.removeFromFavorites(product);
                        } else {
                          _favoritesController.addToFavorites(product);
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
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        _favoritesController.isFavorite(product)
                            ? Icons.favorite
                            : Icons.favorite_border,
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
              padding: const EdgeInsets.all(8), // Reduced padding from 12 to 8
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    style: GoogleFonts.roboto(
                      fontWeight: FontWeight.w600,
                      fontSize: 13, // Slightly smaller font
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2), // Reduced spacing
                  Text(
                    '\$${product.productPrice.toStringAsFixed(2)}',
                    style: GoogleFonts.roboto(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 15, // Slightly smaller font
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 28, // Reduced button height from 32 to 28
                    child: ElevatedButton(
                      onPressed: () {
                        _cartController.addToCart(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.productName} added to cart'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Add to Cart', style: TextStyle(fontSize: 11)), // Smaller font for button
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

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'electronics':
        return Icons.devices;
      case 'clothing':
      case 'fashion':
        return Icons.checkroom;
      case 'food':
      case 'groceries':
        return Icons.restaurant;
      case 'books':
        return Icons.book;
      case 'sports':
        return Icons.sports_soccer;
      case 'home':
      case 'furniture':
        return Icons.home;
      case 'beauty':
        return Icons.face_retouching_natural;
      case 'toys':
        return Icons.toys;
      default:
        return Icons.category;
    }
  }
}
