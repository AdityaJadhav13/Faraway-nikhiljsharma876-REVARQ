import 'package:flutter_test/flutter_test.dart';
import 'package:solar_intelligence_platform/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SolarIntelligenceApp());
    expect(find.text('Solar Intelligence'), findsOneWidget);
  });
}
