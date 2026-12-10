import 'dart:js_interop';

import 'package:web/web.dart' as web;

extension type _Estimate._(JSObject _) implements JSObject {
  external double? get quota;
  external double? get usage;
}

Future<int> getFreeBytes() async {
  return 1 << 31;
}

Future<int> getTotalBytes() async {
  return 1 << 31;
}

Future<int?> getReportedFreeBytes() async {
  try {
    final estimate =
        (await web.window.navigator.storage.estimate().toDart) as _Estimate;
    final quota = estimate.quota;
    final usage = estimate.usage;
    if (quota == null || usage == null) return null;
    return (quota - usage).toInt();
  } catch (_) {
    return null;
  }
}
