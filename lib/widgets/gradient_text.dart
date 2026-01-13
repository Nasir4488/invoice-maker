import 'package:flutter/material.dart';

class GradientText extends StatelessWidget {
 final String text;
 final TextStyle? style;
 final Gradient gradient;
  const GradientText({super.key,required this.text,required this.gradient,this.style});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, -30, bounds.width, bounds.height),
      ),
      child: Text(
        text,
        style: style?.copyWith(color: Colors.white) ??
            const TextStyle(color: Colors.white,fontSize: 30,letterSpacing: -1,fontWeight: FontWeight.w900).copyWith(
              shadows: [
                Shadow(
                  offset: const Offset(2, 2),
                  blurRadius: 4,
                  color: Colors.black.withOpacity(0.3),
                ),
              ],
            ),
      ),

    );
  }
}
