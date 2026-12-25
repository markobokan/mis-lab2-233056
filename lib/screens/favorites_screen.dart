
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import 'recipe_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesService = FavoritesService.instance;
    final mealService = MealService();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE76F51),
        foregroundColor: Colors.white,
        title: const Text('Favorite Recipes'),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: favoritesService,
        builder: (context, child) {
          final ids = favoritesService.favoriteIds.toList();

          if (ids.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 65,
                    color: Color(0xFFE76F51),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No favorite recipes yet.',
                    style: TextStyle(fontSize: 17),
                  ),
                ],
              ),
            );
          }

          return FutureBuilder<List<Meal>>(
            key: ValueKey(ids.join(',')),
            future: Future.wait(
              ids.map((id) => mealService.getMealDetails(id)),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFE76F51),
                  ),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('Failed to load favorite recipes.'),
                );
              }

              final meals = snapshot.data ?? [];

              return LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1200
                      ? 4
                      : constraints.maxWidth >= 700
                      ? 3
                      : 2;

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisExtent: 270,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];

                      return MealCard(
                        meal: meal,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailsScreen(
                                mealId: meal.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
