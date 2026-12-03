import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../notifiers/recording_session_state.dart';

void noticeReducedQuality(BuildContext context, RecordingResult result) {
  if (!result.degraded) return;
  showQuickNotice(
    context,
    AppLocalizations.of(context).recording_savedQualityReduced,
    sign: Sign.info,
  );
}
