import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_mark.dart';
import '../../../../shared/widgets/entrance_glass.dart';

class EntrancePhotoPanel extends StatelessWidget {
  const EntrancePhotoPanel({super.key});

  static const double width = 540;
  static const double _corner = 22;
  static const double _blur = 14;
  static const double _inset = 20;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    const cardShape = BorderRadius.all(Radius.circular(20));
    return SizedBox(
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_corner),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(EntrancePhoto.login.asset, fit: BoxFit.cover),
                  ColoredBox(color: colors.photoShade),
                ],
              ),
            ),
            Positioned(
              left: _inset,
              right: _inset,
              bottom: _inset,
              child: ClipRRect(
                borderRadius: cardShape,
                child: BackdropFilter(
                  filter: ImageFilter.compose(
                    outer: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
                    inner: EntranceGlass.saturate,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.glassCard,
                      borderRadius: cardShape,
                      border: Border.all(color: AppColors.glassRing),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10,
                        children: [
                          Row(
                            spacing: 12,
                            children: [
                              AppMark(
                                size: MarkSize.panel,
                                color: colors.onColor,
                              ),
                              Flexible(
                                child: Text(
                                  l10n.auth_oralCollector,
                                  style: text.titleLarge?.copyWith(
                                    color: colors.onColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: Text(
                              l10n.auth_heroTagline,
                              style: text.bodyMedium?.copyWith(
                                color: colors.onColor.withValues(alpha: 0.92),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
