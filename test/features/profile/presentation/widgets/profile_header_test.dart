import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/profile/presentation/widgets/profile_header.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';

void main() {
  testWidgets('a tap on the camera disc\'s overhang picks the photo', (
    tester,
  ) async {
    var picks = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: ProfileHeader(
              user: const User(
                id: 'u1',
                email: 'a@x.org',
                displayName: 'Maria Souza',
                isPlatformAdmin: false,
              ),
              isUploadingAvatar: false,
              colors: AppColors.light,
              theme: ThemeData.light(),
              onPickAvatar: () => picks++,
              onEditName: () {},
            ),
          ),
        ),
      ),
    );
    final corner =
        tester.getBottomRight(find.byType(AppDisc)) - const Offset(1, 1);

    await tester.tapAt(corner);

    expect(picks, 1);
  });
}
