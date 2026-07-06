import 'package:flutter_test/flutter_test.dart';
import 'package:material_app/app.dart';

void main() {
  testWidgets('App renders without crash', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialAppWidget());
    // Basic smoke test — app should not throw during build
    expect(tester.takeException(), isNull);
  });
}
