import 'package:flutter/material.dart';
import 'expandable_bar.dart';

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const DemoScreen(),
    ));

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  final pages = GlobalKey<NavigatorState>();
  int index = 0;

  Future<void> select(int next, Offset globalCenter) async {
    if (next == index) return;
    final previous = index;
    final box = pages.currentContext!.findRenderObject()! as RenderBox;
    final origin = box.globalToLocal(globalCenter);

    setState(() => index = next);
    await pages.currentState!.push<void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 460),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, animation, secondary) => _Section(next),
        transitionsBuilder: (_, animation, secondary, child) {
          if (animation.isCompleted) return child;
          final progress = Curves.easeInOutCubic.transform(animation.value);
          return ClipPath(
            clipper: _CircleMask(origin, progress),
            child: child,
          );
        },
      ),
    );

    if (mounted) setState(() => index = previous);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xff0c0c0e),
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              NavigatorPopHandler(
                onPop: () => pages.currentState!.pop(),
                child: Navigator(
                  key: pages,
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (_, animation, secondary) => const _Section(0),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: SizedBox(
                    width: 370,
                    child: ExpandableBar(index: index, onSelect: select),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section(this.index);
  final int index;

  static const colors = [
    Color(0xff0c0c0e), // Home
    Color(0xff102237), // Inbox
    Color(0xff302015), // Notifications
    Color(0xff251936), // Layers
  ];

  @override
  Widget build(BuildContext context) {
    final (title, icon) = tabs[index];
    return ColoredBox(
      color: colors[index],
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}

class _CircleMask extends CustomClipper<Path> {
  const _CircleMask(this.origin, this.progress);
  final Offset origin;
  final double progress;

  @override
  Path getClip(Size size) {
    final bounds = Offset.zero & size;
    final radius = [
      bounds.topLeft,
      bounds.topRight,
      bounds.bottomLeft,
      bounds.bottomRight,
    ]
        .map((corner) => (corner - origin).distance)
        .reduce((a, b) => a > b ? a : b);

    return Path()
      ..addOval(Rect.fromCircle(
        center: origin,
        radius: radius * progress,
      ));
  }

  @override
  bool shouldReclip(_CircleMask oldClipper) =>
      oldClipper.origin != origin || oldClipper.progress != progress;
}
