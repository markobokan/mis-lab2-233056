
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../screens/recipe_details_screen.dart';
import 'meal_service.dart';
import 'navigation_service.dart';

class NotificationService {
  static final NotificationService instance =
  NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static const int _notificationId = 1;

  Future<void> initialize() async {
    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        openRandomRecipe();
      },
    );

    final launchDetails =
    await _notifications.getNotificationAppLaunchDetails();

    if (launchDetails?.didNotificationLaunchApp ?? false) {
      await openRandomRecipe();
    }
  }

  Future<void> openRandomRecipe() async {
    try {
      final meal = await MealService().getRandomMeal();

      NavigationService.navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => RecipeDetailsScreen(
            mealId: meal.id,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Could not open random recipe: $e');
    }
  }

  Future<bool> requestPermission() async {
    final androidImplementation = _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final granted =
    await androidImplementation?.requestNotificationsPermission();

    return granted ?? false;
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await _notifications.cancel(id: _notificationId);

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id: _notificationId,
      title: 'Recipe of the Day 🍽️',
      body: 'Open Recipe App and discover a delicious recipe!',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_recipe_channel',
          'Daily Reminder',
          channelDescription: 'Daily recipe reminder',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    await _notifications.cancel(id: _notificationId);
  }
}
