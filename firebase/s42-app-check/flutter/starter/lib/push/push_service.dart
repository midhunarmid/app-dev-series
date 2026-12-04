import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import 'push_links.dart';
import 'token_store.dart';

/// Push notifications (session 39): tokens, foreground display, and taps.
///
/// Note: firebase_messaging 17 adds register() / onRegistered, which give a Firebase
/// Installation ID as the send target, and deprecates the token calls below. The token
/// flow is what the backend (and the Android app) use today, so this session keeps it;
/// moving to installation IDs is the same idea: an address per app instance, stored
/// under the user, refreshed, and removed on sign-out.
class PushService {
  PushService(this._fcm, this._tokens, this._router);
  final FirebaseMessaging _fcm;
  final TokenStore _tokens;
  final GoRouter _router;
  final _local = FlutterLocalNotificationsPlugin();
  StreamSubscription<String>? _refresh;

  /// Set up the plugin and the 'orders' channel once, at start-up.
  Future<void> init() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel('orders', 'Order updates'));

    FirebaseMessaging.onMessage.listen(_showInForeground); // the warm-up fix
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data['link'] as String?));
    final initial = await _fcm.getInitialMessage(); // a tap that launched a killed app
    if (initial != null) _open(initial.data['link'] as String?);
  }

  /// Ask in context ("Tell me when it ships"), then save the token under the user.
  Future<bool> registerDevice(String uid) async {
    final settings = await _fcm.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return false;
    // ignore: deprecated_member_use
    final token = await _fcm.getToken();
    if (token != null) await _tokens.save(uid, token);
    await _refresh?.cancel();
    // ignore: deprecated_member_use
    _refresh = _fcm.onTokenRefresh.listen((t) => _tokens.save(uid, t));
    return true;
  }

  /// Sign-out: delete the token here and on the server (session 33's checklist).
  Future<void> unregister(String uid) async {
    // ignore: deprecated_member_use
    final token = await _fcm.getToken();
    await _refresh?.cancel();
    if (token != null) await _tokens.delete(uid, token);
    // ignore: deprecated_member_use
    await _fcm.deleteToken();
  }

  void _showInForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    final route = routeForLink(message.data['link'] as String?);
    if (route != null && _router.state.uri.path == route) return; // already on that order
    _local.show(
      id: message.messageId.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('orders', 'Order updates'),
      ),
      payload: message.data['link'] as String?,
    );
  }

  void _open(String? link) {
    final route = routeForLink(link);
    if (route != null) _router.go(route); // through the login guard, like any deep link
  }
}
