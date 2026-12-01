import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_pick_field.dart';
import '../notifiers/member_notifier.dart';
import 'project_member_picker_sheet.dart';

class MemberPickField extends ConsumerWidget {
  const MemberPickField({
    super.key,
    required this.projectId,
    required this.placeholder,
    required this.chosenUserId,
    required this.onChanged,
  });

  final String projectId;
  final String placeholder;
  final String? chosenUserId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref
        .watch(memberNotifierProvider)
        .members
        .where((m) => m.userId == chosenUserId)
        .firstOrNull;
    return AppPickField(
      placeholder: placeholder,
      value: member == null ? null : (member.displayName ?? member.email),
      onCard: true,
      onTap: () async {
        final picked = await showProjectMemberPickerSheet(
          context,
          projectId: projectId,
          selected: member,
        );
        if (picked == null) return;
        onChanged(picked.userId.isEmpty ? null : picked.userId);
      },
    );
  }
}
