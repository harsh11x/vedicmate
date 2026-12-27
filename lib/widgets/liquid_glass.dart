import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Warm liquid-glass surface with real backdrop blur, specular border and a
/// soft top sheen. Use [tint] to shift the glass toward a warm colour.
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? tint;
  final double blur;
  final double borderOpacity;
  final bool isDark;
  final List<BoxShadow>? boxShadow;

  const LiquidGlass({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius,
    this.tint,
    this.blur = 22,
    this.borderOpacity = 0.55,
    this.isDark = false,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(26);
    final base = tint ?? (isDark ? AppTheme.darkSurfaceRaised : AppTheme.divineSurface);

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.34 : 0.10),
                blurRadius: 30,
                offset: const Offset(0, 16),
                spreadRadius: -8,
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        AppTheme.darkSurfaceRaised.withOpacity(0.78),
                        base.withOpacity(0.62),
                      ]
                    : [
                        Colors.white.withOpacity(0.78),
                        base.withOpacity(0.66),
                      ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(borderOpacity * 0.22)
                    : Colors.white.withOpacity(borderOpacity),
                width: 1.2,
              ),
            ),
            child: Stack(
              children: [
                // Specular sheen along the top edge.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [
                            Colors.white.withOpacity(isDark ? 0.10 : 0.38),
                            Colors.white.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: padding ?? EdgeInsets.zero,
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Press-animated glass button with a gentle scale + highlight.
class LiquidGlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final Color? tint;
  final bool isDark;
  final double blur;

  const LiquidGlassButton({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius,
    this.tint,
    this.isDark = false,
    this.blur = 20,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: LiquidGlass(
          borderRadius: widget.borderRadius,
          tint: widget.tint,
          isDark: widget.isDark,
          blur: widget.blur,
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Warm animated aurora backdrop: soft drifting golden/copper orbs behind
/// content. Designed to sit behind glass surfaces so the blur has something
/// beautiful to refract.
class WarmAuroraBackground extends StatefulWidget {
  final Widget child;
  final bool isDark;
  final bool animate;

  const WarmAuroraBackground({
    super.key,
    required this.child,
    this.isDark = false,
    this.animate = true,
  });

  @override
  State<WarmAuroraBackground> createState() => _WarmAuroraBackgroundState();
}

class _WarmAuroraBackgroundState extends State<WarmAuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (widget.animate) _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [
                        Color(0xFF0D0C0A),
                        Color(0xFF1A140E),
                        Color(0xFF221A13),
                      ]
                    : const [
                        Color(0xFFFFF6EA),
                        Color(0xFFF8ECDC),
                        Color(0xFFF3E3CE),
                      ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return IgnorePointer(
                child: Stack(
                  children: [
                    _orb(
                      top: -80 + 30 * t,
                      left: -70 + 40 * t,
                      size: 300,
                      color: AppTheme.divineGoldLight
                          .withOpacity(isDark ? 0.22 : 0.38),
                    ),
                    _orb(
                      top: 240 - 40 * t,
                      right: -90 + 30 * t,
                      size: 280,
                      color: AppTheme.sacredCopper
                          .withOpacity(isDark ? 0.20 : 0.26),
                    ),
                    _orb(
                      bottom: -60 + 40 * t,
                      left: -40 + 30 * t,
                      size: 320,
                      color: const Color(0xFFE9A23B)
                          .withOpacity(isDark ? 0.16 : 0.24),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }

  Widget _orb({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required Color color,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withOpacity(0.0)],
          ),
        ),
      ),
    );
  }
}
