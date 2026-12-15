
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'recipe_details_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealService mealService = MealService();
  final TextEditingController searchController =
  TextEditingController();

  late Future<List<Category>> categoriesFuture;

  String searchQuery = '';
  bool loadingRandom = false;

  @override
  void initState() {
    super.initState();
    categoriesFuture = mealService.getCategories();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void searchCategories(String query) {
    setState(() {
      searchQuery = query.toLowerCase().trim();
    });
  }

  Future<void> openRandomRecipe() async {
    if (loadingRandom) return;

    setState(() {
      loadingRandom = true;
    });

    try {
      final meal = await mealService.getRandomMeal();

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecipeDetailsScreen(
            mealId: meal.id,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load random recipe.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loadingRandom = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE76F51),
        foregroundColor: Colors.white,
        title: const Text(
          'Recipe App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Random Recipe',
            onPressed: loadingRandom ? null : openRandomRecipe,
            icon: loadingRandom
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
            decoration: const BoxDecoration(
              color: Color(0xFFE76F51),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discover Delicious Food',
                  style: TextStyle(
                    fontSize: 25,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Find your favorite recipes and start cooking!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: searchController,
                  onChanged: searchCategories,
                  decoration: InputDecoration(
                    hintText: 'Search categories...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        searchCategories('');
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
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: Text(
              'Food Categories',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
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
                        const Text('Failed to load categories.'),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              categoriesFuture =
                                  mealService.getCategories();
                            });
                          },
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                final categories = (snapshot.data ?? [])
                    .where(
                      (category) => category.name
                      .toLowerCase()
                      .contains(searchQuery),
                )
                    .toList();

                if (categories.isEmpty) {
                  return const Center(
                    child: Text('No categories found.'),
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

                    final cardWidth =
                        (width -
                            padding * 2 -
                            spacing * (crossAxisCount - 1)) /
                            crossAxisCount;

                    final imageHeight =
                    (cardWidth * 0.72)
                        .clamp(120.0, 220.0);

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        padding, 0, padding, 20,
                      ),
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisExtent: imageHeight + 112,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];

                        return CategoryCard(
                          category: category,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MealsScreen(
                                  category: category.name,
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
            ),
          ),
        ],
      ),
    );
  }
}
