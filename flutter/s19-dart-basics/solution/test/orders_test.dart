import 'package:dart_basics/orders.dart';
import 'package:test/test.dart';

void main() {
  group('parseOrder', () {
    test('parses a good order', () {
      final o = parseOrder({'id': '1', 'title': 'Tea', 'total_minor': 1999, 'currency': 'INR', 'status': 'shipped'});
      expect(o?.status, OrderStatus.shipped);
      expect(o?.total, const Money(1999, 'INR'));
    });

    test('the session 24 warm-up: a missing note is fine', () {
      final o = parseOrder({'id': '4', 'title': 'Tumbler', 'total_minor': 100, 'currency': 'INR'});
      expect(o?.note, isNull);
    });

    test('an unknown status becomes processing', () {
      final o = parseOrder({'id': '3', 'title': 'Chai', 'total_minor': 100, 'currency': 'INR', 'status': 'on_hold'});
      expect(o?.status, OrderStatus.processing);
    });

    test('a bad shape returns null instead of throwing', () {
      expect(parseOrder({'id': 7, 'title': 'Oops'}), isNull);
      expect(parseOrder('not a map'), isNull);
      expect(parseOrder({'id': '1', 'title': 'x', 'total_minor': -5, 'currency': 'INR'}), isNull);
    });
  });

  test('describe covers every state', () {
    expect(describe(const Loading()), 'Loading…');
    expect(describe(const Loaded([])), 'No orders yet');
    expect(describe(const Failed(offline: true)), 'You are offline');
  });

  test('records return two values', () {
    final (count, total) = summarise([
      const Order(id: '1', title: 'a', total: Money(100, 'INR')),
      const Order(id: '2', title: 'b', total: Money(250, 'INR')),
    ]);
    expect(count, 2);
    expect(total, const Money(350, 'INR'));
  });

  test('loadDashboard runs both futures in parallel', () async {
    final started = DateTime.now();
    final (name, orders) = await loadDashboard(
      () => Future.delayed(const Duration(milliseconds: 200), () => 'Asha'),
      () => Future.delayed(const Duration(milliseconds: 200), () => <Order>[]),
    );
    expect(name, 'Asha');
    expect(orders, isEmpty);
    expect(DateTime.now().difference(started).inMilliseconds, lessThan(390));
  });

  test('parses a big list in another isolate', () async {
    final raw = List.generate(5000, (i) => {'id': '$i', 'title': 't', 'total_minor': i, 'currency': 'INR'});
    final orders = await parseManyInBackground([...raw, 'junk']);
    expect(orders.length, 5000);
  });
}
