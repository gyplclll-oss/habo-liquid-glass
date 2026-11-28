import 'package:flutter/material.dart';

/// Immersive wallpaper painted behind the liquid-glass chrome.
///
/// Soft colour blooms give the glass layers something to refract. Kept as
/// plain gradients (no blur filters) so it costs almost nothing to render.
class HaboGlassBackground extends StatelessWidget {
  const HaboGlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF0B0F0C) : const Color(0xFFF4F7F4);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: base),
          if (isDark) ...[
            const _Bloom(
              alignment: Alignment(-0.9, -0.85),
              color: Color(0xFF0E3B22),
              size: 1.2,
            ),
            const _Bloom(
              alignment: Alignment(1.0, -0.25),
              color: Color(0xFF122A4A),
              size: 1.05,
            ),
            const _Bloom(
              alignment: Alignment(-0.3, 1.05),
              color: Color(0xFF12301F),
              size: 1.1,
            ),
          ] else ...[
            const _Bloom(
              alignment: Alignment(-0.9, -0.85),
              color: Color(0xFFB9F5C6),
              size: 1.15,
            ),
            const _Bloom(
              alignment: Alignment(1.0, -0.35),
              color: Color(0xFFD6E6FF),
              size: 1.0,
            ),
            const _Bloom(
              alignment: Alignment(-0.4, 1.0),
              color: Color(0xFFE9FFF0),
              size: 1.1,
            ),
          ],
        ],
      ),
    );
  }
}

class _Bloom extends StatelessWidget {
  const _Bloom({
    required this.alignment,
    required this.color,
    required this.size,
  });

  final Alignment alignment;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: size,
        heightFactor: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0.0)],
              stops: const [0.0, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}