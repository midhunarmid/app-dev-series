/// Turns a link from a push message into an app route, or null.
/// A push payload is data, and data can be wrong: only our own domain, only known paths.
String? routeForLink(String? link) {
  final uri = Uri.tryParse(link ?? '');
  if (uri == null || uri.scheme != 'https' || uri.host != 'shop.example.com') return null;
  final segments = uri.pathSegments;
  if (segments.length == 2 && segments.first == 'orders' && segments[1].isNotEmpty) {
    return '/orders/${segments[1]}'; // the same routes as deep links (session 23)
  }
  return null;
}
