import 'package:flutter/material.dart';

const tools = [
  ('Trim', Icons.content_cut),
  ('Crop', Icons.crop),
  ('Enhance', Icons.auto_fix_high),
  ('Text', Icons.text_fields),
  ('Audio', Icons.music_note),
  ('Speed', Icons.speed),
  ('Duplicate', Icons.file_copy_outlined),
  ('Undo', Icons.undo),
  ('Share', Icons.ios_share),
  ('Save', Icons.bookmark_border),
  ('Delete', Icons.delete_outline),
];

class ToolGrid extends StatelessWidget {
  const ToolGrid({super.key});

  Widget tile(int i) => _ToolButton(index: i);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(6),
        child: Column(children: [
          for (int row = 0; row < 3; row++)
            Expanded(
                child: Row(children: [
              for (int i = row * 4; i < row * 4 + 4; i++)
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: i < tools.length ? tile(i) : const SizedBox.shrink(),
                )),
            ])),
        ]),
      );
}

class _ToolButton extends StatefulWidget {
  const _ToolButton({required this.index});
  final int index;

  @override
  State<_ToolButton> createState() => _ToolButtonState();
}

class _ToolButtonState extends State<_ToolButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = tools[widget.index];
    const speed = Duration(milliseconds: 100);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => debugPrint(label),
        onHighlightChanged: (value) => setState(() => pressed = value),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedScale(
            scale: pressed ? 1.10 : 1,
            duration: speed,
            child: AnimatedContainer(
              duration: speed,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pressed ? Colors.white60 : const Color(0xff262629),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 22, color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(child: Text(label, style: const TextStyle(fontSize: 10))),
        ]),
      ),
    );
  }
}
