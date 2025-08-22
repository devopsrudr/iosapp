import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/favorites_controller.dart';
import '../../../widgets/favorite_product_card.dart';
import '../../../widgets/empty_favorites_widget.dart';
import '../../../models/product_model.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: Consumer<FavoritesController>(
        builder: (context, favoritesController, child) {
          final favorites = favoritesController.favorites;
          
          if (favorites.isEmpty) {
            return const EmptyFavoritesWidget();
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final product = favorites[index];
              return FavoriteProductCard(
                favoriteItem: product,
                favoritesController: favoritesController,
              );
            },
          );
        },
      ),
    );
  }
}