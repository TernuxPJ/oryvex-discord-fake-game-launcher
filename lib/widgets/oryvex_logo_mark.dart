import 'package:flutter/material.dart';

import '../theme/oryvex_theme.dart';

class OryvexLogoMark extends StatelessWidget {
  const OryvexLogoMark({
    super.key,
    this.size = 34,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final asset = size <= 48
        ? 'assets/logo/oryvex_logo_64.png'
        : 'assets/logo/oryvex_logo_256.png';

    return Container(
      width: size,
      height: size,
      decoration: showGlow
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.24),
              boxShadow: [
                BoxShadow(
                  color: OryvexColors.bluePrimary.withValues(alpha: 0.35),
                  blurRadius: size * 0.45,
                  spreadRadius: 1,
                ),
              ],
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
