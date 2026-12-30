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

class _ExpandableBarState extends State<ExpandableBar> {
  void toggle() => debugPrint('toggle');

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

  Widget panel() => navigation();

  Widget trigger() => IconButton.filled(
        style: IconButton.styleFrom(
          fixedSize: const Size.square(54),
          backgroundColor: const Color(0xff19191c),
          foregroundColor: Colors.white,
        ),
        tooltip: 'Abrir herramientas',
        onPressed: toggle,
        icon: const Icon(Icons.add),
      );

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
              child: ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: ColoredBox(color: const Color(0xff17171a), child: panel()),
          )),
          const SizedBox(width: 10),
          trigger(),
        ],
      );
}
