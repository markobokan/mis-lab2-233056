
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService extends ChangeNotifier {
  static final FavoritesService instance = FavoritesService._();

  FavoritesService._();

  static const String _storageKey = 'favorite_meal_ids';

  SharedPreferences? _preferences;
  final Set<String> _favoriteIds = {};

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();

    final savedIds = _preferences!.getStringList(_storageKey) ?? [];

    _favoriteIds
      ..clear()
      ..addAll(savedIds);

    notifyListeners();
  }

  bool isFavorite(String mealId) {
    return _favoriteIds.contains(mealId);
  }

  Future<void> toggleFavorite(String mealId) async {
    if (_favoriteIds.contains(mealId)) {
      _favoriteIds.remove(mealId);
    } else {
      _favoriteIds.add(mealId);
    }

    await _preferences?.setStringList(
      _storageKey,
      _favoriteIds.toList(),
    );

    notifyListeners();
  }
}
