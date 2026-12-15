import 'package:flutter/material.dart';
import 'package:flutter_advanced_calendar/flutter_advanced_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildCalendar(AdvancedCalendarController controller) {
  return MaterialApp(
    home: Scaffold(
      body: AdvancedCalendar(
        controller: controller,
        showNavigationArrows: true,
      ),
    ),
  );
}

Finder _weekViewDay(String day) {
  // Week view lines have no highlighted month, month view lines have one.
  return find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is WeekView && widget.highlightMonth == null,
    ),
    matching: find.text(day),
  );
}

void main() {
  // 2023-08-12 is a Saturday, so the first week is 2023-08-06..2023-08-12.
  final selectedDate = DateTime(2023, 8, 12);

  testWidgets('month view opens on the month shown by the week view',
      (tester) async {
    final controller = AdvancedCalendarController(selectedDate);
    await tester.pumpWidget(_buildCalendar(controller));
    expect(find.text('August 2023'), findsOneWidget);

    // Week view: go back two weeks, to 2023-07-23..2023-07-29.
    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    expect(find.text('July 2023'), findsOneWidget);

    // Open the month view: it must show July, not August.
    await tester.tap(find.byType(HandleBar));
    await tester.pumpAndSettle();
    expect(find.text('July 2023'), findsOneWidget);

    // One month back from July is June. Before the fix the month view was
    // still on August, so this went to July.
    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    expect(find.text('June 2023'), findsOneWidget);
  });

  testWidgets('tapping a date in the week view shows the month of that date',
      (tester) async {
    final controller = AdvancedCalendarController(selectedDate);
    await tester.pumpWidget(_buildCalendar(controller));

    // Week view: go back one week, to 2023-07-30..2023-08-05.
    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    expect(find.text('July 2023'), findsOneWidget);

    await tester.tap(_weekViewDay('2'));
    await tester.pumpAndSettle();
    expect(controller.value, DateTime.utc(2023, 8, 2, 12));
    expect(find.text('August 2023'), findsOneWidget);

    await tester.tap(_weekViewDay('31'));
    await tester.pumpAndSettle();
    expect(controller.value, DateTime.utc(2023, 7, 31, 12));
    expect(find.text('July 2023'), findsOneWidget);

    // The month view opens on July as well.
    await tester.tap(find.byType(HandleBar));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_forward_ios));
    await tester.pumpAndSettle();
    expect(find.text('August 2023'), findsOneWidget);
  });
}
