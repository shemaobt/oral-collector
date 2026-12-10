import 'package:analyzer/dart/ast/ast.dart' show ConstructorName;
import 'package:analyzer/dart/element/element.dart' show InterfaceElement;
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

  static bool _isFlutterBanned(ConstructorName name) =>
      _isBannedPiece(name.staticElement?.enclosingElement3);

  static bool _isBannedPiece(InterfaceElement? piece) {
    if (piece == null || !_banned.contains(piece.name)) return false;
    final library = piece.library.source.uri;
    return library.isScheme('package') &&
        library.pathSegments.first == 'flutter';
  }

  @override
  void run(
    CustomLintResolver resolver,
    ErrorReporter reporter,
    CustomLintContext context,
  ) {
    if (isKitLintExempt(resolver.path)) return;
    context.registry.addInstanceCreationExpression((node) {
      if (_isFlutterBanned(node.constructorName)) reporter.atNode(node, _code);
    });
    context.registry.addConstructorReference((node) {
      if (_isFlutterBanned(node.constructorName)) reporter.atNode(node, _code);
    });
    context.registry.addExtendsClause((node) {
      final piece = node.superclass.type?.element;
      if (piece is InterfaceElement && _isBannedPiece(piece)) {
        reporter.atNode(node, _code);
      }
    });
  }
}
