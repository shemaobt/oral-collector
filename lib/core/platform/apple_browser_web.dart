import 'package:web/web.dart' as web;

bool isAppleBrowser() => web.window.navigator.vendor.startsWith('Apple');
