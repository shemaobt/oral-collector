import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';

class PartRow extends StatelessWidget {
  const PartRow({
    super.key,
    required this.name,
    required this.times,
    required this.detail,
    this.out = false,
    this.onTap,
  });

  final String name;
  final String times;
  final String detail;
  final bool out;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = out ? colors.secondary : colors.foreground;
    final title = text.bodyLarge!.copyWith(fontSize: 17, color: ink);

    return Pressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              AppDisc(
                tone: DiscTone.onCard,
                child: BrushSign(out ? Sign.scissors : Sign.tag),
              ),
              Expanded(
                child: Column(
                  spacing: 2,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: name,
                        style: title.copyWith(fontWeight: FontWeight.w600),
                        children: [
                          TextSpan(
                            text: ' · $times',
                            style: title.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(color: colors.secondary),
                    ),
                  ],
                ),
              ),
              BrushSign(Sign.next, size: 14, color: colors.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
