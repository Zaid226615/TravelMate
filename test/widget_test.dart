
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelmate/views/api_test_screen.dart';

void main() {
  testWidgets(
    'TravelMate API Test Screen loads successfully',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ApiTestScreen(),
        ),
      );

      expect(
        find.text('API Integration Test'),
        findsOneWidget,
      );

      expect(
        find.text('TravelMate API Testing'),
        findsOneWidget,
      );

      expect(
        find.text('Load API Data (200)'),
        findsOneWidget,
      );

      expect(
        find.text('Test HTTP 400'),
        findsOneWidget,
      );

      expect(
        find.text('Test HTTP 500'),
        findsOneWidget,
      );
    },
  );
}
