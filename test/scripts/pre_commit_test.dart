import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const steps = [
  'flutter pub get',
  'flutter analyze --no-fatal-infos',
  'dart format --set-exit-if-changed lib/ test/',
  'dart run custom_lint',
];

void main() {
  late Directory root;
  late File calls;

  String git(String copy, List<String> arguments) {
    final result = Process.runSync(
      'git',
      [
        '-c',
        'user.name=someone',
        '-c',
        'user.email=someone@test',
        ...arguments,
      ],
      workingDirectory: copy,
      environment: {
        'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
        'HOME': root.path,
      },
      includeParentEnvironment: false,
    );
    expect(result.exitCode, 0, reason: '${result.stderr}');
    return '${result.stdout}';
  }

  void installTool(String name) {
    final tool = File('${root.path}/bin/$name')
      ..createSync(recursive: true)
      ..writeAsStringSync('''
#!/bin/sh
echo "$name \$* in \$(pwd -P)" >> "${calls.path}"
env | grep -E '^GIT_(DIR|INDEX_FILE|WORK_TREE|PREFIX)=' >> "${calls.path}"
exit 0
''');
    Process.runSync('chmod', ['+x', tool.path]);
  }

  setUp(() {
    root = Directory(
      Directory.systemTemp
          .createTempSync('pre_commit_test_')
          .resolveSymbolicLinksSync(),
    );
    calls = File('${root.path}/calls');
    ['flutter', 'dart', 'fvm'].forEach(installTool);
    Directory('${root.path}/main/.githooks').createSync(recursive: true);
    File(
      '.githooks/pre-commit',
    ).copySync('${root.path}/main/.githooks/pre-commit');
    git('${root.path}/main', ['init', '-q']);
    git('${root.path}/main', ['add', '-A']);
    git('${root.path}/main', ['commit', '-q', '-m', 'start']);
    git('${root.path}/main', ['config', 'core.hooksPath', '.githooks']);
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('in a second working copy the four steps run there, and git does not '
      'point the Flutter kit at the project', () {
    git('${root.path}/main', ['worktree', 'add', '-q', '../second']);

    git('${root.path}/second', ['commit', '--allow-empty', '-m', 'change']);

    expect(calls.readAsLinesSync(), [
      for (final step in steps) '$step in ${root.path}/second',
    ]);
  });

  test('in the main working copy with FVM the four steps run through it', () {
    Directory('${root.path}/main/.fvm').createSync();

    git('${root.path}/main', ['commit', '--allow-empty', '-m', 'change']);

    expect(calls.readAsLinesSync(), [
      for (final step in steps) 'fvm $step in ${root.path}/main',
    ]);
  });
}
