import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/single_flight_runner.dart';

void main() {
  test('a call during a flight runs again after it', () async {
    final gates = <Completer<void>>[];
    final runner = SingleFlightRunner(() async {
      final gate = Completer<void>();
      gates.add(gate);
      await gate.future;
    }, onError: (_, _) {});

    runner.run();
    await Future<void>.delayed(Duration.zero);
    runner.run();
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(1), reason: 'only one run in flight at a time');

    gates.first.complete();
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(2), reason: 'the call during the flight is kept');
  });

  test('many calls during one flight run once more', () async {
    final gates = <Completer<void>>[];
    final runner = SingleFlightRunner(() async {
      final gate = Completer<void>();
      gates.add(gate);
      await gate.future;
    }, onError: (_, _) {});

    runner.run();
    runner.run();
    runner.run();
    runner.run();
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(1));

    gates[0].complete();
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(2));

    gates[1].complete();
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(2), reason: 'extra calls collapse into one re-run');

    runner.run();
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(3), reason: 'an idle runner runs immediately');
  });

  test('routes errors to onError instead of dropping them', () async {
    Object? captured;
    final runner = SingleFlightRunner(
      () async => throw StateError('boom'),
      onError: (e, _) => captured = e,
    );

    runner.run();
    await Future<void>.delayed(Duration.zero);

    expect(captured, isA<StateError>());
  });

  test(
    'a later run still reports its own error after an earlier success',
    () async {
      final errors = <Object>[];
      var shouldThrow = false;
      final runner = SingleFlightRunner(() async {
        if (shouldThrow) throw StateError('late boom');
      }, onError: (e, _) => errors.add(e));

      runner.run();
      await Future<void>.delayed(Duration.zero);
      expect(errors, isEmpty);

      shouldThrow = true;
      runner.run();
      await Future<void>.delayed(Duration.zero);
      expect(errors, hasLength(1));
    },
  );
}
