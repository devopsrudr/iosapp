import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/controllers/category_controller.dart';
import 'package:iosapp/models/category.dart';

class CategoryItemWidget extends StatefulWidget {
  const CategoryItemWidget({super.key});

  @override
  State<CategoryItemWidget> createState() => _CategoryItemWidgetState();
}

class _CategoryItemWidgetState extends State<CategoryItemWidget> {
  final CategoryController _categoryController = CategoryController();
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Fetch category names as strings
      final categoryNames = await _categoryController.fetchCategories();
      
      // Convert strings to Category objects
      final categories = categoryNames.map((name) => Category.fromString(name)).toList();

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      print('Error fetching categories: $error');
      setState(() {
        _categories = _getDefaultCategories();
        _isLoading = false;
      });
    }
  }

  List<Category> _getDefaultCategories() {
    return [
      Category.fromString('Electronics'),
      Category.fromString('Fashion'),
      Category.fromString('Home & Garden'),
      Category.fromString('Sports'),
      Category.fromString('Books'),
      Category.fromString('Beauty'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categories',
                  style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to all categories screen
                  },
                  child: Text(
                    'View All',
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.purple,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return _buildCategoryItem(category);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(Category category) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          // Category Icon Container
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.purple[50],
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.purple[200]!,
                width: 2,
              ),
            ),
            child: category.image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.network(
                      category.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _getCategoryIcon(category.name);
                      },
                    ),
                  )
                : _getCategoryIcon(category.name),
          ),
          const SizedBox(height: 8),
          // Category Name
          Text(
            category.name,
            style: GoogleFonts.quicksand(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _getCategoryIcon(String categoryName) {
    IconData iconData;
    Color iconColor = Colors.purple[600]!;

    switch (categoryName.toLowerCase()) {
      case 'electronics':
        iconData = Icons.devices;
        break;
      case 'fashion':
        iconData = Icons.checkroom;
        break;
      case 'home & garden':
      case 'home':
        iconData = Icons.home;
        break;
      case 'sports':
      case 'sports & outdoors':
        iconData = Icons.sports_soccer;
        break;
      case 'books':
        iconData = Icons.menu_book;
        break;
      case 'beauty':
      case 'beauty & personal care':
        iconData = Icons.face_retouching_natural;
        break;
      case 'automotive':
        iconData = Icons.directions_car;
        break;
      case 'toys':
      case 'toys & games':
        iconData = Icons.toys;
        break;
      default:
        iconData = Icons.category;
        break;
    }

    return Icon(
      iconData,
      color: iconColor,
      size: 28,
    );
  }
}
