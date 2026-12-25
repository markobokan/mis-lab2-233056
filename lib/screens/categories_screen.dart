import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'recipe_details_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealService mealService = MealService();

  final TextEditingController searchController =
  TextEditingController();

  late Future<List<Category>> categoriesFuture;

  String searchQuery = '';

  bool loadingRandom = false;
  bool dailyReminderEnabled = false;
  bool loadingReminder = true;

  int reminderHour = 20;
  int reminderMinute = 0;

  @override
  void initState() {
    super.initState();

    categoriesFuture = mealService.getCategories();
    loadReminderPreference();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadReminderPreference() async {
    final preferences = await SharedPreferences.getInstance();

    final enabled =
        preferences.getBool('daily_recipe_reminder') ?? false;

    final hour =
        preferences.getInt('daily_recipe_hour') ?? 20;

    final minute =
        preferences.getInt('daily_recipe_minute') ?? 0;

    if (enabled) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: hour,
        minute: minute,
      );
    }

    if (!mounted) return;

    setState(() {
      dailyReminderEnabled = enabled;
      reminderHour = hour;
      reminderMinute = minute;
      loadingReminder = false;
    });
  }

  Future<void> selectReminderTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: reminderHour,
        minute: reminderMinute,
      ),
    );

    if (selectedTime == null) return;

    setState(() {
      reminderHour = selectedTime.hour;
      reminderMinute = selectedTime.minute;
    });

    final preferences = await SharedPreferences.getInstance();

    await preferences.setInt(
      'daily_recipe_hour',
      reminderHour,
    );

    await preferences.setInt(
      'daily_recipe_minute',
      reminderMinute,
    );

    if (dailyReminderEnabled) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: reminderHour,
        minute: reminderMinute,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminder time set to ${formatReminderTime()}.',
        ),
      ),
    );
  }

  String formatReminderTime() {
    final hour = reminderHour.toString().padLeft(2, '0');
    final minute = reminderMinute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  Future<void> toggleDailyReminder() async {
    if (loadingReminder) return;

    setState(() {
      loadingReminder = true;
    });

    try {
      final preferences = await SharedPreferences.getInstance();

      if (dailyReminderEnabled) {
        await NotificationService.instance.cancelDailyReminder();

        await preferences.setBool(
          'daily_recipe_reminder',
          false,
        );

        if (!mounted) return;

        setState(() {
          dailyReminderEnabled = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Daily recipe reminder disabled.'),
          ),
        );
      } else {
        final permissionGranted =
        await NotificationService.instance.requestPermission();

        if (!permissionGranted) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notification permission was not granted.',
              ),
            ),
          );

          return;
        }

        await NotificationService.instance.scheduleDailyReminder(
          hour: reminderHour,
          minute: reminderMinute,
        );

        await preferences.setBool(
          'daily_recipe_reminder',
          true,
        );

        if (!mounted) return;

        setState(() {
          dailyReminderEnabled = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Daily reminder set for ${formatReminderTime()}.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not update the daily reminder.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loadingReminder = false;
        });
      }
    }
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
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Choose reminder time',
            onPressed: selectReminderTime,
            icon: const Icon(Icons.access_time),
          ),
          IconButton(
            tooltip: dailyReminderEnabled
                ? 'Disable daily reminder'
                : 'Enable daily reminder',
            onPressed:
            loadingReminder ? null : toggleDailyReminder,
            icon: loadingReminder
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Icon(
              dailyReminderEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_none,
            ),
          ),
          IconButton(
            tooltip: 'Random Recipe',
            onPressed:
            loadingRandom ? null : openRandomRecipe,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Food Categories',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                if (dailyReminderEnabled)
                  Text(
                    formatReminderTime(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFE76F51),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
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
                        const Text(
                          'Failed to load categories.',
                        ),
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