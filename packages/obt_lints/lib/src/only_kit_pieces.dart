import 'package:analyzer/error/error.dart' show ErrorSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';

import 'kit_path.dart';

class OnlyKitPieces extends DartLintRule {
  const OnlyKitPieces() : super(code: _code);

  static const _code = LintCode(
    name: 'only_kit_pieces',
    problemMessage:
        "Raw Material piece in a screen. Use the kit's piece from "
        'lib/shared/widgets (ADR-0012); if the kit lacks it, add it there first.',
    errorSeverity: ErrorSeverity.WARNING,
  );

  static const _banned = {
    'ElevatedButton',
    'FilledButton',
    'TextButton',
    'OutlinedButton',
    'IconButton',
    'FloatingActionButton',
    'Card',
    'ListTile',
    'TextField',
    'TextFormField',
    'Checkbox',
    'Switch',
    'Radio',
    'Chip',
    'FilterChip',
    'ChoiceChip',
    'ActionChip',
    'InputChip',
    'SnackBar',
    'AlertDialog',
    'CircularProgressIndicator',
    'LinearProgressIndicator',
    'BoxShadow',
    'TextStyle',
    'CheckboxListTile',
    'SwitchListTile',
    'DropdownButtonFormField',
    'SegmentedButton',
  };

  @override
  void run(
    CustomLintResolver resolver,
    ErrorReporter reporter,
    CustomLintContext context,
  ) {
    if (isKitLintExempt(resolver.path)) return;
    context.registry.addInstanceCreationExpression((node) {
      if (_banned.contains(node.constructorName.type.element?.name)) {
        reporter.atNode(node, _code);
      }
    });
  }
}
