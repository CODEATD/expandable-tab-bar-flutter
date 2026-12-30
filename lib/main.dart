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
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xff0c0c0e),
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(child: Text(tabs[index].$1)),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: SizedBox(
                    width: 370,
                    child: ExpandableBar(
                      index: index,
                      onSelect: (i) => setState(() => index = i),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
