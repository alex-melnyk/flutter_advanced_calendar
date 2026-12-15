import 'package:flutter/material.dart';
import 'package:flutter_advanced_calendar/flutter_advanced_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const labels = [
    'Today',
    "Aujourd'hui",
    'A very long label for the today button',
  ];

  for (final width in [360.0, 400.0, 800.0]) {
    for (final label in labels) {
      testWidgets('header fits in $width px with "$label"', (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AdvancedCalendar(
                // September has the longest English month name.
                controller: AdvancedCalendarController(DateTime(2023, 9, 12)),
                showNavigationArrows: true,
                todayLabel: label,
              ),
            ),
          ),
        );

        // A RenderFlex overflow is reported as an exception.
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text(label)).right,
          lessThanOrEqualTo(width),
        );
        expect(
          tester.getRect(find.text('September 2023')).right,
          lessThanOrEqualTo(width),
        );
      });
    }
  }
}
