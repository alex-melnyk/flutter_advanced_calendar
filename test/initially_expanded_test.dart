import 'package:flutter/material.dart';
import 'package:flutter_advanced_calendar/flutter_advanced_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

double _calendarBodyHeight(WidgetTester tester) {
  // The calendar body is the SizedBox that holds the week and month pages.
  final body = find.ancestor(
    of: find.byType(Stack),
    matching: find.byType(SizedBox),
  );
  return tester.getSize(body.first).height;
}

Widget _buildCalendar({bool? initiallyExpanded}) {
  return MaterialApp(
    home: Scaffold(
      body: initiallyExpanded == null
          ? AdvancedCalendar(
              controller: AdvancedCalendarController(DateTime(2023, 8, 12)),
            )
          : AdvancedCalendar(
              controller: AdvancedCalendarController(DateTime(2023, 8, 12)),
              initiallyExpanded: initiallyExpanded,
            ),
    ),
  );
}

void main() {
  testWidgets('starts collapsed by default', (tester) async {
    await tester.pumpWidget(_buildCalendar());
    expect(_calendarBodyHeight(tester), 32.0);
  });

  testWidgets('starts expanded with initiallyExpanded', (tester) async {
    await tester.pumpWidget(_buildCalendar(initiallyExpanded: true));
    expect(_calendarBodyHeight(tester), 32.0 * 6);

    // It can still be collapsed by dragging the calendar up.
    await tester.drag(find.byType(AdvancedCalendar), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_calendarBodyHeight(tester), 32.0);
  });
}
