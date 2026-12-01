import 'package:flutter_test/flutter_test.dart';
import 'package:render_jank/main.dart';

void main() {
  testWidgets('the countdown ticking does not rebuild the product rows', (tester) async {
    await tester.pumpWidget(const JankApp());
    final afterFirstFrame = ProductRow.builds;
    expect(afterFirstFrame, greaterThan(0));

    // Five seconds of countdown ticks.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(ProductRow.builds, afterFirstFrame,
        reason: 'Only SaleCountdown should rebuild when the timer fires');
    expect(find.textContaining('Sale ends in'), findsOneWidget);
  });
}
