import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Liquid Glass surface: backdrop blur, translucent fill, hairline edge
/// and a soft top sheen — the MyFinance / iOS glass look.
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final VoidCallback? onTap;
  final bool shadow;

  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding,
    this.blur = AppColors.glassBlur,
    this.onTap,
    this.shadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final borderRadius = BorderRadius.circular(radius);

    final fill = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [
              Colors.white.withValues(alpha: 0.10),
              Colors.white.withValues(alpha: 0.05),
            ]
          : [
              Colors.white.withValues(alpha: 0.72),
              Colors.white.withValues(alpha: 0.52),
            ],
    );

    Widget surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: fill,
        borderRadius: borderRadius,
        border: Border.all(color: context.glassBorder, width: 0.7),
      ),
      child: Stack(
        children: [
          // Glossy sheen along the top edge.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 36,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(radius),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: isDark ? 0.06 : 0.20),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );

    if (onTap != null) {
      surface = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: surface,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : const [],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: surface,
        ),
      ),
    );
  }
}

/// Frosted bar for top app bars: blur + translucent scaffold colour +
/// hairline bottom edge.
class GlassBar extends StatelessWidget {
  final Widget child;
  final bool bottomBorder;

  const GlassBar({super.key, required this.child, this.bottomBorder = true});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppColors.glassBlur,
          sigmaY: AppColors.glassBlur,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: context.bg.withValues(alpha: context.isDark ? 0.62 : 0.66),
            border: bottomBorder
                ? Border(bottom: BorderSide(color: context.border, width: 0.5))
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Press feedback with a soft liquid squish.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Circular glass icon button.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? color;
  final double size;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final button = PressableScale(
      onTap: onTap,
      child: LiquidGlass(
        radius: size / 2,
        shadow: false,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.5, color: color ?? context.textM),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Small tinted capsule badge.
class GlassPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const GlassPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class GlassBarItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const GlassBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Floating Liquid Glass bottom bar with a sliding solid-blue capsule,
/// liquid squish on change, solid active icon / outline inactive icons.
class LiquidGlassBottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<GlassBarItem> items;

  const LiquidGlassBottomBar({
    super.key,
    required this.index,
    required this.onChanged,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      radius: 32,
      padding: const EdgeInsets.all(6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / items.length;
          return SizedBox(
            height: 52,
            child: Stack(
              children: [
                // Sliding solid-blue capsule with a liquid squish.
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  left: index * itemWidth,
                  top: 0,
                  bottom: 0,
                  width: itemWidth,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(index),
                    tween: Tween(begin: 0.88, end: 1.0),
                    duration: const Duration(milliseconds: 480),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scaleX: scale, child: child),
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.accent,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: context.accent.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onChanged(i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                      scale: animation,
                                      child: child,
                                    ),
                                child: Icon(
                                  i == index
                                      ? items[i].selectedIcon
                                      : items[i].icon,
                                  key: ValueKey(i == index),
                                  size: 22,
                                  color: i == index
                                      ? Colors.white
                                      : context.textM,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                items[i].label,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: i == index
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == index
                                      ? Colors.white
                                      : context.textM,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
