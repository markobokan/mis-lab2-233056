
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categories = data['categories'];

      return categories
          .map((json) => Category.fromJson(json))
          .toList();
    }

    throw Exception('Failed to load categories');
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals.map((json) => Meal.fromJson(json)).toList();
    }

    throw Exception('Failed to load meals');
  }

  Future<List<Meal>> searchMeals(
      String query, {
        String? category,
      }) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeComponent(query)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      final results = meals
          .map((json) => Meal.fromJson(json))
          .toList();

      if (category != null) {
        return results
            .where((meal) =>
        meal.category?.toLowerCase() ==
            category.toLowerCase())
            .toList();
      }

      return results;
    }

    throw Exception('Failed to search meals');
  }

  Future<Meal> getMealDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final meals = data['meals'];

      if (meals == null || meals.isEmpty) {
        throw Exception('Recipe not found');
      }

      return Meal.fromJson(meals[0]);
    }

    throw Exception('Failed to load recipe details');
  }

  Future<Meal> getRandomMeal() async {
    final url = Uri.parse('$baseUrl/random.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final meals = data['meals'];

      if (meals == null || meals.isEmpty) {
        throw Exception('Random recipe not found');
      }

      return Meal.fromJson(meals[0]);
    }

    throw Exception('Failed to load random recipe');
  }
}
