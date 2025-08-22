import 'package:flutter/material.dart';
import 'package:iosapp/views/screens/nav_screens/widgets/header_widget.dart';
import 'package:iosapp/views/screens/nav_screens/widgets/banner_widget.dart';
import 'package:iosapp/views/screens/nav_screens/widgets/category_item_widget.dart';
import 'package:iosapp/views/screens/nav_screens/widgets/product_item_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeaderWidget(),
            BannerWidget(),
            CategoryItemWidget(),
            
            // Popular Products Section
            ProductItemWidget(
              title: 'Popular Products',
              productType: 'popular',
            ),
            
            // Recommended Products Section
            ProductItemWidget(
              title: 'Recommended for You',
              productType: 'recommended',
            ),
            
            // All Products Section
            ProductItemWidget(
              title: 'All Products',
              productType: 'all',
            ),
            
            const SizedBox(height: 80), // Extra bottom spacing for FABs
          ],
        ),
      ),
    );
  }
}