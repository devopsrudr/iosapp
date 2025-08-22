import 'package:flutter/material.dart';
import 'package:iosapp/models/product_model.dart';
import 'package:iosapp/controllers/favorites_controller.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final FavoritesController favoritesController;

  const ProductCard({
    super.key,
    required this.product,
    required this.favoritesController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(product.imageUrl),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              product.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, color: Colors.green),
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: () {
                  favoritesController.addToFavorites(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to favorites!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text('Add to Favorites'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
