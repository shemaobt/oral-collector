import 'dart:js_interop';

import 'package:web/web.dart' as web;

final _askBeforeLeaving = ((web.BeforeUnloadEvent event) {
  event.preventDefault();
  event.returnValue = 'leave';
}).toJS;

void setLeaveWarning(bool on) => on
    ? web.window.addEventListener('beforeunload', _askBeforeLeaving)
    : web.window.removeEventListener('beforeunload', _askBeforeLeaving);
