import 'package:flutter_test/flutter_test.dart';

import 'package:calorie_track/app.dart';

void main() {
  testWidgets('CalorieTrack app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const CalorieTrackApp());

    expect(find.text('CalorieTrack'), findsOneWidget);
  });
}
