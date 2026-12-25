import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/categories_screen.dart';
import 'services/favorites_service.dart';
import 'services/firebase_messaging_service.dart';
import 'services/notification_service.dart';
import 'services/navigation_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FavoritesService.instance.initialize();
  await FirebaseMessagingService.instance.initialize();
  await NotificationService.instance.initialize();

  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: NavigationService.navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Recipe App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE76F51),
        ),
        fontFamily: 'Roboto',
      ),
      home: const CategoriesScreen(),
    );
  }
}