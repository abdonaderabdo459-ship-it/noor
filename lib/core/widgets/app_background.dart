import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';

/// خلفية التطبيق: أرضية مسطّحة بلون اللوحة، بلا تدرجات ولا هالات.
class AppBackground extends StatelessWidget {
  const AppBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: AppPalette.of(context).ground, child: child);
  }
}
