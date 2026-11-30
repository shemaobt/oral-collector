import '../../../core/router/tab_visits.dart';
import '../brush_sign.dart';

class TabItem {
  const TabItem({required this.path, required this.label, required this.sign});

  final String path;
  final String label;
  final Sign sign;

  ShellTab get tab => ShellTab.values.byName(path.substring(1));
}
