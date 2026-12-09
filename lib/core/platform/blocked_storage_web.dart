import 'package:flutter/services.dart' show PlatformException;
import 'package:web/web.dart' as web;

bool isBlockedStorage(Object error) =>
    error is PlatformException ||
    error is web.DOMException && error.name == 'SecurityError';
