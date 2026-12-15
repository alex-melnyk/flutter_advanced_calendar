import 'package:flutter_advanced_calendar/flutter_advanced_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the initial date is stored like a selected date', () {
    final controller = AdvancedCalendarController(DateTime(2023, 8, 12, 18));

    expect(controller.value, DateTime.utc(2023, 8, 12, 12));

    controller.value = DateTime(2023, 8, 13, 7);
    expect(controller.value, DateTime.utc(2023, 8, 13, 12));
  });
}
