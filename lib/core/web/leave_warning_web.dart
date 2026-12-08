import 'dart:js_interop';

import 'package:web/web.dart' as web;

final _ask = ((web.BeforeUnloadEvent event) {
  event.preventDefault();
  event.returnValue = 'leave';
}).toJS;

void setLeaveWarning(bool on) => on
    ? web.window.addEventListener('beforeunload', _ask)
    : web.window.removeEventListener('beforeunload', _ask);
