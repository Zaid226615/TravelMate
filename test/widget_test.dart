import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travelmate/main.dart';

void main() {
  testWidgets('TravelMate app loads successfully',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (context) => AppViewModel(),
            child: const TravelMateApp(),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('TravelMate'), findsOneWidget);
        expect(find.text('Welcome to TravelMate!'), findsOneWidget);
      });
}