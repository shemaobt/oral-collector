import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(boxShadow: [BoxShadow(blurRadius: 2)]),
    child: FilledButton(onPressed: () {}, child: child),
  );
}
