import 'dart:ui' as ui;
import 'dart:math' as math;
import 'tool_grid.dart';
import 'package:flutter/material.dart';

const tabs = [
  ('Home', Icons.home_outlined),
  ('Inbox', Icons.inbox_outlined),
  ('Notifications', Icons.notifications_none),
  ('Layers', Icons.layers_outlined),
];

class ExpandableBar extends StatefulWidget {
  const ExpandableBar({super.key, required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;

  @override
  State<ExpandableBar> createState() => _ExpandableBarState();
}

class _ExpandableBarState extends State<ExpandableBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion;

  @override
  void initState() {
    super.initState();
    motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      reverseDuration: const Duration(milliseconds: 350),
    );
  }

  bool get opening =>
      motion.status == AnimationStatus.forward ||
      motion.status == AnimationStatus.completed;

  void toggle() {
    if (opening) {
      motion.reverse();
    } else {
      motion.forward();
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  Widget navigation() => SizedBox(
        height: 54,
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment:
                  Alignment(-1 + 2 * widget.index / (tabs.length - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / tabs.length,
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: const ShapeDecoration(
                    color: Color(0xff29292c),
                    shape: StadiumBorder(),
                  ),
                ),
              ),
            ),
            Row(children: [
              for (int i = 0; i < tabs.length; i++)
                Expanded(
                    child: Semantics(
                  selected: i == widget.index,
                  child: IconButton(
                    tooltip: tabs[i].$1,
                    onPressed: () => widget.onSelect(i),
                    icon: Icon(tabs[i].$2),
                  ),
                )),
            ]),
          ],
        ),
      );

  double phase(double t, double start, double end) =>
      Interval(start, end, curve: Curves.easeInOut).transform(t);

  Widget panel(double t) {
    final width = 1 -
        .47 * phase(t, .20, .48) +
        .52 * phase(t, .48, .83) -
        .05 * phase(t, .83, 1);
    final height = 54 + 186 * phase(t, .27, .82);
    final radius = 27 - 3 * t;
    final showTools = t >= .48;
    final visible = showTools ? phase(t, .48, .85) : 1 - phase(t, .22, .48);
    final sigma = 5 * (1 - visible);
    final content = showTools ? const ToolGrid() : navigation();

    return Transform.scale(
      scaleX: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xff17171a),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white12, width: .7),
          ),
          child: IgnorePointer(
            ignoring: motion.isAnimating,
            child: Stack(children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: showTools ? 238 : 52,
                child: visible == 1
                    ? content
                    : Opacity(
                        opacity: visible,
                        child: ImageFiltered(
                          imageFilter:
                              ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                          child: content,
                        ),
                      ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget trigger(double t) {
    final pulse = math.sin(math.pi * t);
    return Transform.scale(
      scale: 1 + .19 * pulse,
      child: IconButton.filled(
        style: IconButton.styleFrom(
          fixedSize: const Size.square(54),
          backgroundColor: Color.lerp(
            const Color(0xff19191c),
            Colors.white70,
            pulse,
          ),
          foregroundColor: Colors.white,
        ),
        tooltip: opening ? 'Cerrar herramientas' : 'Abrir herramientas',
        onPressed: toggle,
        icon: Transform.rotate(
          angle: math.pi / 4 * phase(t, .28, .85),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: motion,
        builder: (context, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: panel(motion.value)),
            const SizedBox(width: 10),
            trigger(motion.value),
          ],
        ),
      );
}
