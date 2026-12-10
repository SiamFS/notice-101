import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// As long as a card takes to open, so motion feels the same everywhere.
const _fadeDuration = Duration(milliseconds: 200);

/// Fades [child] in when the language changes, so the switch reads as one
/// calm step instead of a jump.
///
/// Only opacity changes, so nothing below rebuilds while it runs, and open
/// cards, scroll position and the chosen filter all stay.
class LocaleFadeIn extends StatefulWidget {
  const LocaleFadeIn({super.key, required this.child});

  final Widget child;

  @override
  State<LocaleFadeIn> createState() => _LocaleFadeInState();
}

class _LocaleFadeInState extends State<LocaleFadeIn>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: _fadeDuration,
    value: 1,
  );
  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  /// Null until the first build, so opening the screen doesn't fade.
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale;
    final changed = _locale != null && _locale != locale;
    _locale = locale;
    // "Remove animations" in the phone's settings means an instant switch.
    if (changed && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  // The page colour sits behind the fade; without it the screen would
  // fade in from the black window behind the app.
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: FadeTransition(opacity: _opacity, child: widget.child),
  );
}
