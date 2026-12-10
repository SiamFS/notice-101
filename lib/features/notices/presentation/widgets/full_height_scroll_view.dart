import 'package:material_ui/material_ui.dart';

/// Lets a message that fills the screen still be pulled to refresh.
class FullHeightScrollView extends StatelessWidget {
  const FullHeightScrollView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
    );
  }
}
