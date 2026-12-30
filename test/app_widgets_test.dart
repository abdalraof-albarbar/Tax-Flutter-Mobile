import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/widgets/app_bottom_nav_bar.dart';
import 'package:tax_inspector_mobile/view/widgets/app_text_field.dart';

const items = [
  AppNavItem(
    label: 'الرئيسية',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  AppNavItem(
    label: 'المهام',
    icon: Icons.assignment_outlined,
    selectedIcon: Icons.assignment_rounded,
    count: 2,
    countLabel: 'مهام جديدة',
  ),
];

Future<void> show(WidgetTester tester, Widget body, {Widget? bar}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: body, bottomNavigationBar: bar),
        ),
      ),
    );

void main() {
  testWidgets('the bottom bar opens tabs and says what waits in them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    int? opened;
    await show(
      tester,
      const SizedBox(),
      bar: AppBottomNavBar(
        items: items,
        selectedIndex: 0,
        onSelected: (i) => opened = i,
      ),
    );

    expect(find.text('2'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.bySemanticsLabel('المهام، مهام جديدة: 2'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    await tester.tap(find.text('المهام'));
    expect(opened, 1);
    semantics.dispose();
  });

  testWidgets('a text field is announced with its name', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await show(
      tester,
      AppTextField(controller: controller, label: 'كلمة المرور'),
    );

    expect(find.text('كلمة المرور'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(label: 'كلمة المرور', isTextField: true),
    );
    semantics.dispose();
  });
}
