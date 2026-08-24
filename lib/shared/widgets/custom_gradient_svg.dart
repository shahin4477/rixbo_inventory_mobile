import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class GradientSvgIcon extends StatelessWidget {
  final String assetPath;
  final double height;
  final double width;
  final LinearGradient gradient;

  const GradientSvgIcon({
    super.key,
    required this.assetPath,
    required this.gradient,
    required this.height,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: SvgPicture.asset(
        assetPath,
        height: height,
        width: width,
      ),
    );
  }
}