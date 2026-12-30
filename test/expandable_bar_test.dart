import 'package:expandable_tab_bar/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('conserva Inbox y permite invertir la apertura', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DemoScreen()));
    await tester.tap(find.byTooltip('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir herramientas'));
    await tester.pumpAndSettle();
    expect(find.text('Trim'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Duplicate'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar herramientas'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir herramientas'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Trim'), findsNothing);
    expect(find.byTooltip('Abrir herramientas'), findsOneWidget);
    expect(find.text('Inbox'), findsOneWidget);
  });
  testWidgets('la máscara cambia de pantalla y Atrás recupera Inbox',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DemoScreen()));
    await tester.tap(find.byTooltip('Inbox'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Layers'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 230));
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('Layers'), findsOneWidget);
    expect(find.byTooltip('Abrir herramientas'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('Layers'), findsNothing);
  });
}
