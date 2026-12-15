
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/main.dart';

void main() {
  testWidgets('Recipe App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeApp());

    expect(find.text('Recipe App'), findsOneWidget);
    expect(find.text('Discover Delicious Food'), findsOneWidget);
  });
}
