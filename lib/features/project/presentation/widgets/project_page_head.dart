import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../domain/entities/project.dart';

class ProjectPageHead extends StatelessWidget {
  const ProjectPageHead({super.key, required this.project, this.wide = false});

  final Project project;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = AppColors.of(context).secondary;
    final language = project.languageName;
    final description = project.description;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: wide ? 6 : 8,
        children: [
          Text(
            project.name,
            style: text.headlineSmall?.copyWith(
              height: 1.15,
              letterSpacing: -0.016 * 24,
            ),
          ),
          if (language != null && language.isNotEmpty)
            Row(
              spacing: 6,
              children: [
                BrushSign(Sign.globe, size: 14, color: muted),
                Flexible(
                  child: Text(
                    language,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: muted,
                    ),
                  ),
                ),
              ],
            ),
          if (description != null && description.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: wide ? 0 : 4),
              child: Text(
                description,
                style: text.bodyMedium?.copyWith(fontSize: 15, height: 1.45),
              ),
            ),
        ],
      ),
    );
  }
}
