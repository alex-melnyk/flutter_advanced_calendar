import 'package:flutter/material.dart';
import 'package:flutter_advanced_calendar/flutter_advanced_calendar.dart';
import 'package:flutter_advanced_calendar/src/datetime_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Widget _buildCalendar({
  String? locale,
  int? startWeekDay,
  String todayLabel = 'Today',
}) {
  return MaterialApp(
    home: Scaffold(
      body: AdvancedCalendar(
        controller: AdvancedCalendarController(DateTime(2023, 8, 12)),
        locale: locale,
        startWeekDay: startWeekDay,
        todayLabel: todayLabel,
      ),
    ),
  );
}

List<String> _weekDayNames(WidgetTester tester) {
  return tester.widget<WeekDays>(find.byType(WeekDays)).weekNames;
}

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  testWidgets('uses English names by default', (tester) async {
    await tester.pumpWidget(_buildCalendar());

    expect(find.text('August 2023'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(_weekDayNames(tester), ['S', 'M', 'T', 'W', 'T', 'F', 'S']);
  });

  testWidgets('starts the week names at startWeekDay', (tester) async {
    await tester.pumpWidget(_buildCalendar(startWeekDay: 1));

    expect(_weekDayNames(tester), ['M', 'T', 'W', 'T', 'F', 'S', 'S']);
  });

  testWidgets('uses the names of the given locale', (tester) async {
    await tester.pumpWidget(
      _buildCalendar(
        locale: 'fr',
        startWeekDay: 1,
        todayLabel: "Aujourd'hui",
      ),
    );

    expect(find.text('août 2023'), findsOneWidget);
    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(_weekDayNames(tester), ['L', 'M', 'M', 'J', 'V', 'S', 'D']);
  });

  group('firstDayOfWeek', () {
    // 2023-08-09 is a Wednesday.
    final wednesday = DateTime.utc(2023, 8, 9, 12);

    test('is Sunday by default', () {
      expect(wednesday.firstDayOfWeek(), DateTime.utc(2023, 8, 6, 12));
    });

    test('is never after the date', () {
      for (var startWeekDay = 0; startWeekDay < 7; startWeekDay++) {
        final first = wednesday.firstDayOfWeek(startWeekDay: startWeekDay);
        expect(first.weekday % 7, startWeekDay);
        expect(first.isAfter(wednesday), isFalse);
        expect(wednesday.difference(first).inDays, lessThan(7));
      }
    });
  });
}
