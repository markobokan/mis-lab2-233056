
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import 'favorites_screen.dart';
import 'recipe_details_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({
    super.key,
    required this.category,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealService mealService = MealService();
  final TextEditingController searchController = TextEditingController();

  late Future<List<Meal>> mealsFuture;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    mealsFuture = mealService.getMealsByCategory(widget.category);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void searchMeals(String query) {
    setState(() {
      searchQuery = query.trim();

      if (searchQuery.isEmpty) {
        mealsFuture = mealService.getMealsByCategory(widget.category);
      } else {
        mealsFuture = mealService.searchMeals(
          searchQuery,
          category: widget.category,
        );
      }
    });
  }

  void openRecipe(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(
          mealId: meal.id,
        ),
      ),
    );
  }

  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FavoritesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE76F51),
        foregroundColor: Colors.white,
        title: Text(widget.category),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Favorite Recipes',
            onPressed: openFavorites,
            icon: const Icon(Icons.favorite),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: searchMeals,
              decoration: InputDecoration(
                hintText: 'Search ${widget.category} recipes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    searchMeals('');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: mealsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE76F51),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 10),
                        const Text('Failed to load meals.'),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              mealsFuture = searchQuery.isEmpty
                                  ? mealService.getMealsByCategory(
                                widget.category,
                              )
                                  : mealService.searchMeals(
                                searchQuery,
                                category: widget.category,
                              );
                            });
                          },
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                final meals = snapshot.data ?? [];

                if (meals.isEmpty) {
                  return const Center(
                    child: Text('No meals found.'),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;

                    final crossAxisCount = width >= 1200
                        ? 4
                        : width >= 700
                        ? 3
                        : 2;

                    const spacing = 14.0;
                    const padding = 16.0;

                    final cardWidth = (width -
                        padding * 2 -
                        spacing * (crossAxisCount - 1)) /
                        crossAxisCount;

                    final imageHeight =
                    (cardWidth * 0.72).clamp(120.0, 220.0);

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        padding,
                        0,
                        padding,
                        20,
                      ),
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisExtent: imageHeight + 75,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: meals.length,
                      itemBuilder: (context, index) {
                        final meal = meals[index];

                        return MealCard(
                          meal: meal,
                          onTap: () => openRecipe(meal),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
