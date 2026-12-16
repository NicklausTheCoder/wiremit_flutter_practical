import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

Widget _chips(ThemeData theme) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  home: Scaffold(
    body: Center(
      child: RepaintBoundary(
        key: const ValueKey('chips'),
        child: ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: const Padding(
            padding: EdgeInsets.all(WmSpacing.lg),
            child: Wrap(
              spacing: WmSpacing.sm,
              runSpacing: WmSpacing.sm,
              children: [
                StatusChip(label: 'Pending', tone: WmTone.warning),
                StatusChip(label: 'Paid', tone: WmTone.success),
                StatusChip(label: 'Failed', tone: WmTone.error),
                StatusChip(label: 'Cancelled', tone: WmTone.neutral),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final (name, theme) in [
    ('light', WmTheme.light),
    ('dark', WmTheme.dark),
  ]) {
    testWidgets('status chips match golden ($name)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_chips(theme));
      await expectLater(
        find.byKey(const ValueKey('chips')),
        matchesGoldenFile('goldens/status_chip_$name.png'),
      );
    }, tags: ['golden']);
  }

  testWidgets('status chip exposes its label to screen readers', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: WmTheme.light,
        home: const Scaffold(
          body: StatusChip(label: 'Paid', tone: WmTone.success),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Status: Paid'), findsOneWidget);
  });

  testWidgets('primary button is at least 52 high and 48 wide', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: WmTheme.light,
        home: Scaffold(
          body: Center(
            child: WmButton(label: 'Go', expand: false, onPressed: () {}),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(FilledButton));
    expect(size.height, greaterThanOrEqualTo(52));
    expect(size.width, greaterThanOrEqualTo(48));
  });
}
