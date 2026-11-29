import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';

import '../../../support/router_app.dart';

class _Home extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

class _SyncAt extends SyncNotifier {
  _SyncAt(this._state);

  final SyncState _state;

  @override
  SyncState build() => _state;

  @override
  Future<void> processQueue() async {}
}

class _Network implements ConnectivityService {
  _Network({required this.wifi});

  final bool wifi;

  @override
  Future<bool> get isOnline async => true;

  @override
  Future<bool> get isOnWifi async => wifi;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

const _sayings = [
  'No internet. What you record stays here.',
  '3 waiting for internet',
  '3 waiting for Wi-Fi',
];

void main() {
  group('internet line', () {
    for (final (name, sync, wifi, saying) in [
      ('offline, nothing waiting', const SyncState(), false, _sayings[0]),
      (
        'offline, 3 waiting',
        const SyncState(pendingUploadCount: 3),
        false,
        _sayings[1],
      ),
      (
        'online off Wi-Fi, 3 waiting for Wi-Fi only',
        const SyncState(isOnline: true, pendingUploadCount: 3),
        false,
        _sayings[2],
      ),
      (
        'online on Wi-Fi, 3 waiting',
        const SyncState(isOnline: true, pendingUploadCount: 3),
        true,
        null,
      ),
      ('online, nothing waiting', const SyncState(isOnline: true), false, null),
    ]) {
      testWidgets('$name: ${saying ?? 'no line'}', (tester) async {
        await pumpApp(
          tester,
          at: '/home',
          overrides: [
            homeNotifierProvider.overrideWith(_Home.new),
            syncNotifierProvider.overrideWith(() => _SyncAt(sync)),
            connectivityServiceProvider.overrideWithValue(_Network(wifi: wifi)),
          ],
        );

        for (final each in _sayings) {
          expect(
            find.text(each),
            each == saying ? findsOneWidget : findsNothing,
          );
        }
        expect(find.byType(StatusBanner), findsNothing);
      });
    }
  });
}
