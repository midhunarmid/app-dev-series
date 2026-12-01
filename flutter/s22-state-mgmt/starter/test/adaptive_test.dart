import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_app/main.dart';
import 'package:orders_app/ui/window_size.dart';

Future<void> setWindow(WidgetTester tester, double width, double height) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
}

void main() {
  test('size classes come from width, not device type', () {
    expect(windowSizeOf(390), WindowSize.compact);
    expect(windowSizeOf(700), WindowSize.medium);
    expect(windowSizeOf(1000), WindowSize.expanded);
    expect(windowSizeOf(1400), WindowSize.large);
  });

  testWidgets('a phone-sized window gets a bottom bar and one pane', (tester) async {
    await setWindow(tester, 390, 800);
    await tester.pumpWidget(const OrdersApp());
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Pick an order to see its details'), findsNothing);
  });

  testWidgets('a wide window gets a rail and two panes', (tester) async {
    await setWindow(tester, 1000, 800);
    await tester.pumpWidget(const OrdersApp());
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Pick an order to see its details'), findsOneWidget);

    await tester.tap(find.text('Ceramic mug'));
    await tester.pumpAndSettle();
    expect(find.text('A-1002'), findsWidgets); // detail pane shows the order
  });

  testWidgets('resizing keeps the selected order', (tester) async {
    await setWindow(tester, 1000, 800);
    await tester.pumpWidget(const OrdersApp());
    await tester.tap(find.text('Ceramic mug'));
    await tester.pumpAndSettle();

    await setWindow(tester, 1300, 800); // a bigger window: extended rail
    expect(find.text('Leave at the door'), findsNothing);
    expect(find.text('A-1002'), findsWidgets);
  });
}
