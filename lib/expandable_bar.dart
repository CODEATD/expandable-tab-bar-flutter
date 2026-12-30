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
  final void Function(int index, Offset center) onSelect;

  @override
  State<ExpandableBar> createState() => _ExpandableBarState();
}

class _ExpandableBarState extends State<ExpandableBar>
    with TickerProviderStateMixin {
  double sample(double ms, List<(double, double)> points) {
    for (var i = 1; i < points.length; i++) {
      final (a, x) = points[i - 1];
      final (b, y) = points[i];
      if (ms <= b) return x + (y - x) * ((ms - a) / (b - a)).clamp(0.0, 1.0);
    }
    return points.last.$2;
  }

  late final AnimationController motion;
  late final AnimationController press;

  @override
  void initState() {
    super.initState();
    press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
      reverseDuration: const Duration(milliseconds: 420),
    );
  }

  bool get opening =>
      motion.status == AnimationStatus.forward ||
      motion.status == AnimationStatus.completed;

  void toggle() {
    press.forward(from: 0);
    if (opening) {
      motion.reverse();
    } else {
      motion.forward();
    }
  }

  @override
  void dispose() {
    press.dispose();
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
                  child: Builder(
                    builder: (buttonContext) => IconButton(
                      tooltip: tabs[i].$1,
                      onPressed: () {
                        final box =
                            buttonContext.findRenderObject()! as RenderBox;
                        final center =
                            box.localToGlobal(box.size.center(Offset.zero));
                        widget.onSelect(i, center);
                      },
                      icon: Icon(tabs[i].$2),
                    ),
                  ),
                )),
            ]),
          ],
        ),
      );

  double phase(double t, double start, double end) =>
      Interval(start, end, curve: Curves.easeInOut).transform(t);

  Widget panel(double t) {
    final ms = t * 700;
    final width = sample(ms, const [
      (0, 1),
      (125, 1),
      (150, .94),
      (200, .67),
      (230, .53),
      (250, .70),
      (300, .85),
      (350, .99),
      (400, 1.05),
      (450, 1.06),
      (550, 1.03),
      (625, 1.01),
      (700, 1),
    ]);
    final height = sample(ms, const [
      (0, 54),
      (150, 54),
      (200, 65),
      (230, 139),
      (250, 190),
      (300, 221),
      (350, 242),
      (450, 254),
      (550, 248),
      (700, 240),
    ]);
    final radius = 27 - 3 * t;
    final showTools = ms >= 230;
    final visible = showTools
        ? phase(t, 230 / 700, 365 / 700)
        : 1 - phase(t, 125 / 700, 222 / 700);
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
    final elapsed = press.value * 500;
    final pulse = sample(elapsed, const [
      (0, 0),
      (100, .85),
      (150, .65),
      (225, .24),
      (320, 0),
      (500, 0),
    ]);
    final diameter = sample(elapsed, const [
      (0, 1),
      (100, 1.25),
      (150, 1.25),
      (200, 1.15),
      (250, .97),
      (300, .91),
      (350, .91),
      (450, .96),
      (500, 1),
    ]);
    return Transform.scale(
      scale: diameter,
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
          angle: math.pi / 4 * phase(t, 135 / 700, 310 / 700),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([motion, press]),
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
