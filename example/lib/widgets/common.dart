import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Something colourful, so that glass has something to blur.
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BackdropPainter(Theme.of(context).brightness == Brightness.dark),
    child: child,
  );
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [
                    Color(0xFF1E1B4B),
                    Color(0xFF581C87),
                    Color(0xFF0F3D4C),
                  ]
                : const [
                    Color(0xFF9AD9FB),
                    Color(0xFFC9B8FD),
                    Color(0xFFFFC2CC),
                  ],
          ).createShader(rect),
      );
    final colors = dark
        ? const [Color(0xFF7C3AED), Color(0xFF0E7490), Color(0xFFBE185D)]
        : const [Color(0xFFFDE68A), Color(0xFF6EE7B7), Color(0xFFFB9DB9)];
    for (final (i, (x, y, r)) in const [
      (0.18, 0.35, 0.34),
      (0.55, 0.75, 0.42),
      (0.88, 0.3, 0.38),
    ].indexed) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * y),
        size.shortestSide * r,
        Paint()..color = colors[i].withValues(alpha: 0.75),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) => oldDelegate.dark != dark;
}

/// A title with a card below it.
class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle case final subtitle?)
                        Text(
                          subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

/// Code that can be copied.
class CodeView extends StatelessWidget {
  const CodeView(this.code, {super.key});

  final String code;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Code copied'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Section(
    title: 'Code',
    trailing: TextButton.icon(
      onPressed: () => _copy(context),
      icon: const Icon(Icons.copy_rounded, size: 18),
      label: const Text('Copy'),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF14151C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          code,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontFamilyFallback: ['Menlo', 'Consolas', 'Courier New'],
            fontSize: 12.5,
            height: 1.5,
            color: Color(0xFFD7DAE8),
          ),
        ),
      ),
    ),
  );
}

/// Places cards in as many columns as fit.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children, this.minWidth = 420});

  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / minWidth).floor().clamp(1, 3);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          for (var column = 0; column < columns; column++)
            Expanded(
              child: Column(
                spacing: 16,
                children: [
                  for (var i = column; i < children.length; i += columns)
                    children[i],
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// The scrolling body of a page, not wider than is good to read.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.maxWidth = 1360});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}
