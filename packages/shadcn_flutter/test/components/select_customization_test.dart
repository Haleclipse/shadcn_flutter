import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

Button _findItemButton(WidgetTester tester, String label) {
  return tester.widget<Button>(
    find.ancestor(of: find.text(label), matching: find.byType(Button)),
  );
}

Future<void> _pumpSelectPopup(
  WidgetTester tester, {
  required List<Widget> items,
  String? value = 'apple',
}) async {
  await tester.pumpWidget(
    ShadcnApp(
      home: Scaffold(
        child: Center(
          child: Select<String>(
            value: value,
            placeholder: const Text('Choose'),
            onChanged: (_) {},
            popup: SelectPopup<String>(items: SelectItemList(children: items)),
            itemBuilder: (context, item) => Text('Selected: $item'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text(value == null ? 'Choose' : 'Selected: $value'));
  await tester.pumpAndSettle();
}

void main() {
  group('SelectItemButton selectedIcon', () {
    testWidgets(
      'shows default check icon and reserves trailing space on unselected siblings',
      (tester) async {
        await _pumpSelectPopup(
          tester,
          items: const [
            SelectItemButton<String>(value: 'apple', child: Text('Apple')),
            SelectItemButton<String>(value: 'banana', child: Text('Banana')),
          ],
        );

        expect(find.byIcon(LucideIcons.check), findsOneWidget);
        expect(_findItemButton(tester, 'Apple').trailing, isNotNull);
        expect(
          _findItemButton(tester, 'Banana').trailing,
          isA<SizedBox>().having((box) => box.width, 'width', greaterThan(0)),
        );
      },
    );

    testWidgets('renders custom selectedIcon only on the selected item', (
      tester,
    ) async {
      await _pumpSelectPopup(
        tester,
        items: const [
          SelectItemButton<String>(
            value: 'apple',
            selectedIcon: Icon(LucideIcons.star),
            child: Text('Apple'),
          ),
          SelectItemButton<String>(
            value: 'banana',
            selectedIcon: Icon(LucideIcons.star),
            child: Text('Banana'),
          ),
        ],
      );

      expect(find.byIcon(LucideIcons.star), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsNothing);
      expect(_findItemButton(tester, 'Apple').trailing, isNotNull);
      expect(
        _findItemButton(tester, 'Banana').trailing,
        isA<SizedBox>().having((box) => box.width, 'width', greaterThan(0)),
      );
    });

    testWidgets('hides trailing symmetrically when showSelectedIcon is false', (
      tester,
    ) async {
      await _pumpSelectPopup(
        tester,
        items: const [
          SelectItemButton<String>(
            value: 'apple',
            showSelectedIcon: false,
            child: Text('Apple'),
          ),
          SelectItemButton<String>(
            value: 'banana',
            showSelectedIcon: false,
            child: Text('Banana'),
          ),
        ],
      );

      expect(find.byIcon(LucideIcons.check), findsNothing);
      expect(_findItemButton(tester, 'Apple').trailing, isNull);
      expect(_findItemButton(tester, 'Banana').trailing, isNull);
    });

    testWidgets(
      'hides trailing symmetrically when selectedIcon is SizedBox.shrink()',
      (tester) async {
        await _pumpSelectPopup(
          tester,
          items: const [
            SelectItemButton<String>(
              value: 'apple',
              selectedIcon: SizedBox.shrink(),
              child: Text('Apple'),
            ),
            SelectItemButton<String>(
              value: 'banana',
              selectedIcon: SizedBox.shrink(),
              child: Text('Banana'),
            ),
          ],
        );

        expect(find.byIcon(LucideIcons.check), findsNothing);
        expect(_findItemButton(tester, 'Apple').trailing, isNull);
        expect(_findItemButton(tester, 'Banana').trailing, isNull);
      },
    );
  });

  group('Select expandIcon forwarding', () {
    const popup = SelectPopup<String>(
      items: SelectItemList(
        children: [
          SelectItemButton<String>(value: 'apple', child: Text('Apple')),
        ],
      ),
    );

    testWidgets('ControlledSelect forwards custom and null expandIcon', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadcnApp(
          home: Scaffold(
            child: Column(
              children: [
                ControlledSelect<String>(
                  initialValue: 'apple',
                  onChanged: (_) {},
                  expandIcon: const Icon(LucideIcons.chevronDown),
                  popup: popup,
                  itemBuilder: (context, value) => Text(value),
                ),
                ControlledSelect<String>(
                  initialValue: 'apple',
                  onChanged: (_) {},
                  expandIcon: null,
                  popup: popup,
                  itemBuilder: (context, value) => Text(value),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
      expect(find.byType(SelectExpandIcon), findsNothing);
    });

    testWidgets('MultiSelect forwards custom and null expandIcon', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadcnApp(
          home: Scaffold(
            child: Column(
              children: [
                MultiSelect<String>(
                  value: const ['apple'],
                  onChanged: (_) {},
                  expandIcon: const Icon(LucideIcons.chevronDown),
                  popup: popup,
                  itemBuilder: (context, value) => Text(value),
                ),
                MultiSelect<String>(
                  value: const ['apple'],
                  onChanged: (_) {},
                  expandIcon: null,
                  popup: popup,
                  itemBuilder: (context, value) => Text(value),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
      expect(find.byType(SelectExpandIcon), findsNothing);
    });

    testWidgets('ControlledMultiSelect forwards custom and null expandIcon', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadcnApp(
          home: Scaffold(
            child: Column(
              children: [
                ControlledMultiSelect<String>(
                  initialValue: const ['apple'],
                  onChanged: (_) {},
                  expandIcon: const Icon(LucideIcons.chevronDown),
                  popup: popup,
                  itemBuilder: (context, value) => Text(value),
                ),
                ControlledMultiSelect<String>(
                  initialValue: const ['apple'],
                  onChanged: (_) {},
                  expandIcon: null,
                  popup: popup,
                  itemBuilder: (context, value) => Text(value),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
      expect(find.byType(SelectExpandIcon), findsNothing);
    });
  });
}
