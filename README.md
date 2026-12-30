# Expandable Tab Bar

<p align="center">
  <img src="docs/demo.gif" width="280" alt="La barra cambia de Home a Inbox, despliega las once herramientas y vuelve a Home desde Layers con una transición circular.">
</p>

Demo de Flutter que transforma una barra de cuatro pestañas en un panel de once herramientas. Al tocar una pestaña, una máscara circular se expande desde el icono y revela la nueva pantalla. El menú sigue disponible durante la transición.

## Prueba la interacción

1. Toca **Inbox** y luego **Layers**. Observa cómo cambia el origen del círculo.
2. Pulsa **+**. La barra se estrecha, los iconos se desenfocan y aparece la cuadrícula. Pulsa de nuevo durante la apertura para invertir el movimiento.
3. Mantén pulsado **Undo** y suéltalo. Las herramientas muestran una respuesta visual y registran el toque en la consola. La edición multimedia queda fuera del alcance de la demo.
4. Cierra el panel con **×** y pulsa **Atrás** en Android para volver a Inbox.

## Ejecutar

Proyecto desarrollado con Flutter 3.24.3 y Dart 3.5.3. Desde la raíz del repositorio, con un emulador iniciado o un dispositivo conectado, ejecuta lo siguiente.

```sh
flutter pub get
flutter devices
flutter run
```

Si aparecen varios dispositivos, usa `flutter run -d <id>` con el identificador que devuelve `flutter devices`.

## Cómo funciona

| Archivo | Qué puedes estudiar |
| --- | --- |
| [main.dart](lib/main.dart) | Un navegador anidado mantiene la barra visible. Un `CustomClipper<Path>` calcula el radio hasta la esquina más lejana y recorta la pantalla entrante. |
| [expandable_bar.dart](lib/expandable_bar.dart) | Dos controladores coordinan el movimiento del panel y la pulsación del botón. La barra cambia de contenido cuando la opacidad llega a cero. |
| [tool_grid.dart](lib/tool_grid.dart) | Once botones con iconos de Material y animaciones independientes de escala y color. |

## Verificación

```sh
flutter analyze
flutter test
```

Las [pruebas de widgets](test/expandable_bar_test.dart) comprueban que se conserve la selección al abrir las herramientas, que se pueda interrumpir la apertura y que Atrás recupere la pantalla anterior.
