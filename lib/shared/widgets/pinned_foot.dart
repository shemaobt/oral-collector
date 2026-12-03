import 'package:flutter/widgets.dart';

class PinnedFootRegistry extends ChangeNotifier {
  int _count = 0;
  bool _gone = false;

  bool get any => _count > 0;

  void _change(int by) {
    if (_gone) return;
    _count += by;
    notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

class PinnedFootHost extends InheritedWidget {
  const PinnedFootHost({
    super.key,
    required this.registry,
    required super.child,
  });

  final PinnedFootRegistry registry;

  @override
  bool updateShouldNotify(PinnedFootHost oldWidget) =>
      registry != oldWidget.registry;
}

class PinnedFoot extends StatefulWidget {
  const PinnedFoot({super.key, required this.child});

  final Widget child;

  @override
  State<PinnedFoot> createState() => _PinnedFootState();
}

class _PinnedFootState extends State<PinnedFoot> {
  PinnedFootRegistry? _registry;
  bool _counted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _registry = context
        .getInheritedWidgetOfExactType<PinnedFootHost>()
        ?.registry;
    _count(TickerMode.valuesOf(context).enabled);
  }

  void _count(bool counted) {
    final registry = _registry;
    if (registry == null || counted == _counted) return;
    _counted = counted;
    Future.microtask(() => registry._change(counted ? 1 : -1));
  }

  @override
  void dispose() {
    _count(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
