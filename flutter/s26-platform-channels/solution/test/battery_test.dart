import 'package:battery_bridge/battery.dart';
import 'package:battery_bridge/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const methods = MethodChannel('com.example.battery_bridge/battery');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(methods, null));

  test('reads the level from the native side', () async {
    messenger.setMockMethodCallHandler(methods, (call) async => call.method == 'getLevel' ? 42 : null);
    expect(await const Battery().level(), 42);
  });

  test('a native error becomes null, not a crash', () async {
    messenger.setMockMethodCallHandler(methods, (_) async => throw PlatformException(code: 'UNAVAILABLE'));
    expect(await const Battery().level(), isNull);
  });

  test('no handler on this platform becomes null', () async {
    expect(await const Battery().level(), isNull); // nothing registered: MissingPluginException
  });

  testWidgets('the screen shows the level', (tester) async {
    messenger.setMockMethodCallHandler(methods, (_) async => 87);
    await tester.pumpWidget(const MaterialApp(home: BatteryScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Battery: 87%'), findsOneWidget);
  });
}
