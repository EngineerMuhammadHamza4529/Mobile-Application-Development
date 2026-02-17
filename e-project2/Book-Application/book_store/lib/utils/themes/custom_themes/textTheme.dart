import 'package:flutter/material.dart';

class TTextTheme {
  TTextTheme._();

  // Keep original TextTheme but made const -> non-const so we can add utility later if needed.
  static TextTheme lightTextTheme = const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.black),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black),
    titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
    bodyMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: Colors.black),
    bodySmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black),
    labelMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black),
  );

  static TextTheme darkTextTheme = const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.white),
    titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.white),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
    bodyMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: Colors.white),
    bodySmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.white),
    labelMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.white),
  );
}

/// --------------------
/// Reusable Animated Text Widgets
/// --------------------

/// AnimatedText
/// Fade + slight slide + optional scale entrance for any text widget.
/// - text: the string to show
/// - style: text style (if not provided, it will fallback to Theme.of(context).textTheme.bodyMedium)
/// - duration, curve: customize timing
/// - slideOffset: start offset on the Y axis (positive => slide up)
class AnimatedText extends StatefulWidget {
  const AnimatedText({
    super.key,
    required this.text,
    this.style,
    this.duration = const Duration(milliseconds: 420),
    this.curve = Curves.easeOut,
    this.slideOffset = 12.0,
    this.scale = 1.02,
    this.delay = Duration.zero,
  });

  final String text;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final double slideOffset;
  final double scale;
  final Duration delay;

  @override
  State<AnimatedText> createState() => _AnimatedTextState();
}

class _AnimatedTextState extends State<AnimatedText> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _ctl, curve: Interval(0.0, 1.0, curve: widget.curve));
    _offset = Tween<Offset>(begin: Offset(0, widget.slideOffset / 100), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctl, curve: widget.curve));
    _scale = Tween<double>(begin: widget.scale, end: 1.0)
        .animate(CurvedAnimation(parent: _ctl, curve: widget.curve));

    if (widget.delay == Duration.zero) {
      _ctl.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _ctl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ?? Theme.of(context).textTheme.bodyMedium;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _offset,
        child: ScaleTransition(
          scale: _scale,
          child: Text(widget.text, style: textStyle),
        ),
      ),
    );
  }
}

/// AnimatedTextStyleSwitcher
/// Smoothly animate between two text styles (useful for selected/unselected states)
class AnimatedTextStyleSwitcher extends StatelessWidget {
  const AnimatedTextStyleSwitcher({
    super.key,
    required this.child,
    required this.style,
    this.duration = const Duration(milliseconds: 260),
    this.curve = Curves.easeInOut,
  });

  final Widget child;
  final TextStyle style;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      style: style,
      duration: duration,
      curve: curve,
      child: child,
    );
  }
}

/// StaggeredAnimatedTexts
/// Shows a list of strings one-by-one with a small stagger.
/// Use it for headings lists, intro lines, chips labels, etc.
class StaggeredAnimatedTexts extends StatelessWidget {
  const StaggeredAnimatedTexts({
    super.key,
    required this.texts,
    this.style,
    this.baseDelay = const Duration(milliseconds: 120),
    this.stepDelay = const Duration(milliseconds: 80),
    this.duration = const Duration(milliseconds: 380),
    this.curve = Curves.easeOut,
    this.slideOffset = 10.0,
  });

  final List<String> texts;
  final TextStyle? style;
  final Duration baseDelay;
  final Duration stepDelay;
  final Duration duration;
  final Curve curve;
  final double slideOffset;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? Theme.of(context).textTheme.titleMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < texts.length; i++)
          AnimatedText(
            text: texts[i],
            style: effectiveStyle,
            duration: duration,
            curve: curve,
            slideOffset: slideOffset,
            delay: baseDelay + Duration(milliseconds: stepDelay.inMilliseconds * i),
          )
      ],
    );
  }
}

/// --------------------
/// Helper snippets (comments) — how to use
/// --------------------
/*
Example 1: Single animated heading
  AnimatedText(
    text: 'Discover new reads',
    style: Theme.of(context).textTheme.headlineLarge,
    duration: Duration(milliseconds: 450),
    slideOffset: 14.0,
  );

Example 2: Smooth style change on selected:
  bool selected = true;
  AnimatedTextStyleSwitcher(
    style: selected
        ? Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.blue)
        : Theme.of(context).textTheme.titleLarge!,
    child: Text('Categories'),
  );

Example 3: Staggered lines (intro)
  StaggeredAnimatedTexts(
    texts: ['Good books', 'Great authors', 'Amazing deals'],
    style: Theme.of(context).textTheme.headlineSmall,
    baseDelay: Duration(milliseconds: 120),
    stepDelay: Duration(milliseconds: 90),
  );

Notes:
- If you already added an AppAnimations ThemeExtension (durations/curves), you can read it:
    final animExt = Theme.of(context).extension<AppAnimations>();
  and pass animExt?.medium ?? Duration(milliseconds: 360) to the widgets.
- These widgets are lightweight and safe to use anywhere your Text widgets are used.
*/
