
class Meal {
  final String id;
  final String name;
  final String image;
  final String? category;
  final String? instructions;
  final String? youtube;
  final List<Map<String, String>> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.image,
    this.category,
    this.instructions,
    this.youtube,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Map<String, String>>[];

    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i']?.toString().trim() ?? '';
      final measure = json['strMeasure$i']?.toString().trim() ?? '';

      if (ingredient.isNotEmpty) {
        ingredients.add({
          'ingredient': ingredient,
          'measure': measure,
        });
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'],
      instructions: json['strInstructions'],
      youtube: json['strYoutube'],
      ingredients: ingredients,
    );
  }
}
