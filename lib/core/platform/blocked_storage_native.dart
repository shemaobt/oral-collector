import 'package:flutter/services.dart' show PlatformException;

bool isBlockedStorage(Object error) => error is PlatformException;
