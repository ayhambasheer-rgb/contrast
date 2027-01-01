import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 1.4.11: what shows that something is a control has 3:1 against what
/// is around it. Every control's resting edge is measured where it is drawn.
void main() {
  final controls = <String, Widget>{
    'text field': const ContrastTextField(label: 'Email'),
    'search field': const ContrastSearchField(),
    'secondary button': ContrastButton(
      label: 'Save draft',
      variant: ContrastButtonVariant.secondary,
      onPressed: () {},
    ),
    'outlined button': ContrastButton(
      label: 'Save draft',
      variant: ContrastButtonVariant.outlined,
      onPressed: () {},
    ),
    'icon disc': ContrastIconButton(
      icon: ContrastIcons.search,
      semanticLabel: 'Search',
      variant: ContrastIconButtonVariant.surface,
      onPressed: () {},
    ),
    'chip': ContrastChip(label: 'In stock', onSelected: (_) {}),
    'suggestion chip': ContrastSuggestionChip(
      label: 'Shirts',
      onPressed: () {},
    ),
    'option tile': ContrastOptionTile(
      title: 'Standard',
      selected: false,
      onTap: () {},
    ),
    'segmented control': ContrastSegmentedControl<int>(
      segments: const [
        ContrastOption(value: 1, label: 'Day'),
        ContrastOption(value: 2, label: 'Week'),
      ],
      selected: 1,
      onChanged: (_) {},
    ),
    'quick replies': ContrastQuickReplies(
      options: const ['Yes', 'No'],
      onSelected: (_) {},
    ),
    'composer': ContrastChatComposer(onSend: (_) {}),
  };

  for (final dark in [false, true]) {
    final c = dark ? ContrastColors.dark : ContrastColors.light;
    for (final inCard in [false, true]) {
      for (final MapEntry(key: name, value: control) in controls.entries) {
        final where =
            '${dark ? 'dark' : 'light'} ${inCard ? 'card' : 'canvas'}';
        testWidgets('$name has a 3:1 edge on the $where', (tester) async {
          final key = GlobalKey();
          await tester.pumpWidget(
            MaterialApp(
              theme: ContrastTheme.material(
                dark ? ContrastTheme.dark : ContrastTheme.light,
              ),
              home: Scaffold(
                body: Center(
                  child: RepaintBoundary(
                    key: key,
                    child: ColoredBox(
                      color: inCard ? c.surface : c.canvas,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: ContrastSurfaceScope(
                          filled: !inCard,
                          child: SizedBox(width: 300, child: control),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            _drawsEdge(tester, key, c.borderStrong),
            isTrue,
            reason: 'nothing in $name is drawn in borderStrong',
          );
          final around = inCard ? c.surface : c.canvas;
          expect(
            ContrastPair('edge', c.borderStrong, around, 3).passes,
            isTrue,
          );
        });
      }
    }
  }
}

bool _drawsEdge(WidgetTester tester, GlobalKey key, Color edge) {
  final box = key.currentContext!.findRenderObject()!;
  return _Strokes.of(box).contains(edge.toARGB32());
}

/// The colours of every outline painted under [root].
class _Strokes {
  static Set<int> of(RenderObject root) {
    final found = <int>{};
    final canvas = TestRecordingCanvas();
    root.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    for (final call in canvas.invocations) {
      for (final a in call.invocation.positionalArguments) {
        if (a is Paint) found.add(a.color.toARGB32());
      }
    }
    return found;
  }
}
