import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../samples.dart';
import '../widgets/common.dart';
import 'style_screen.dart';

/// Every style, ready to use.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) => PageBody(
    child: CardGrid(
      children: [
        for (final style in SmartTabStyle.values) StyleCard(style: style),
      ],
    ),
  );
}

class StyleCard extends StatelessWidget {
  const StyleCard({super.key, required this.style});

  final SmartTabStyle style;

  @override
  Widget build(BuildContext context) {
    final (name, purpose) = describe(style);
    // The page around has a DefaultTabController for its own tabs.
    final bar = OwnTabs(
      length: samplesFor(style).length,
      builder: (controller) => SmartTabBar(
        controller: controller,
        style: style,
        tabs: samplesFor(style),
      ),
    );
    return Section(
      title: name,
      subtitle: purpose,
      trailing: IconButton(
        tooltip: 'Open $name',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => StyleScreen(style: style)),
        ),
        icon: const Icon(Icons.arrow_forward_rounded),
      ),
      child: style == SmartTabStyle.liquidGlass
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: GlassBackdrop(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 28,
                  ),
                  child: bar,
                ),
              ),
            )
          : bar,
    );
  }
}

/// Holds a [TabController] for one bar.
class OwnTabs extends StatefulWidget {
  const OwnTabs({super.key, required this.length, required this.builder});

  final int length;
  final Widget Function(TabController controller) builder;

  @override
  State<OwnTabs> createState() => _OwnTabsState();
}

class _OwnTabsState extends State<OwnTabs> with TickerProviderStateMixin {
  late var _controller = TabController(length: widget.length, vsync: this);

  @override
  void didUpdateWidget(OwnTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.length == widget.length) return;
    final old = _controller;
    _controller = TabController(
      length: widget.length,
      initialIndex: old.index.clamp(0, widget.length - 1),
      vsync: this,
    );
    // The bar still listens to it during this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}
