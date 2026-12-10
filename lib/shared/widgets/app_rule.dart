import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

class AppRule extends StatelessWidget {
  const AppRule({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.of(context).border,
      child: const SizedBox(height: 1, width: double.infinity),
    );
  }
}
