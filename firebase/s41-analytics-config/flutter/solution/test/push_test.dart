import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/push/push_links.dart';
import 'package:orders_fire/push/token_store.dart';

void main() {
  setUpAll(FakeFirebaseFirestore.new);

  group('links from push messages', () {
    test('our order links become routes', () {
      expect(routeForLink('https://shop.example.com/orders/Xq3k9'), '/orders/Xq3k9');
    });

    test('anything else is ignored', () {
      expect(routeForLink(null), isNull);
      expect(routeForLink('https://evil.example.net/orders/1'), isNull);
      expect(routeForLink('http://shop.example.com/orders/1'), isNull);
      expect(routeForLink('https://shop.example.com/admin'), isNull);
    });
  });

  test('tokens are saved under the user, idempotently, and deleted on sign-out', () async {
    final db = FakeFirebaseFirestore();
    final tokens = TokenStore(db);
    await tokens.save('alice', 'token-1');
    await tokens.save('alice', 'token-1'); // same token, same document
    expect((await db.collection('users/alice/tokens').get()).docs.map((d) => d.id), ['token-1']);

    await tokens.delete('alice', 'token-1');
    expect((await db.collection('users/alice/tokens').get()).docs, isEmpty);
  });
}
