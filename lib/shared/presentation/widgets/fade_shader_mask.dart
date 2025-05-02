import 'package:flutter/material.dart';

class FadeShaderMask extends StatelessWidget {
  final Widget child;
  final TileMode tileMode;
  const FadeShaderMask({
    super.key,
    required this.child,
    this.tileMode = TileMode.clamp,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.center,
          end: Alignment.bottomCenter,
          tileMode: tileMode,
          colors: [Colors.transparent, Theme.of(context).colorScheme.surface],
          stops: [0.8, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstOut,
      child: child,
    );
  }
}
