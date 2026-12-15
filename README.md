# flutter_advanced_calendar

An advanced calendar provides a rich API for widget customization that opens a new look and feel in your app.

## Advanced Calendar Theme LAF
| Advanced Calendar Light Theme | Advanced Calendar Dark Theme |
|:-:|:-:|
| ![PREVIEW_LIGHT_COLLAPSED](./PREVIEW_LIGHT_COLLAPSED.png) | ![PREVIEW_DARK_COLLAPSED](./PREVIEW_DARK_COLLAPSED.png) |
| ![PREVIEW_LIGHT_EXPANDED](./PREVIEW_LIGHT_EXPANDED.png) | ![PREVIEW_DARK_EXPANDED](./PREVIEW_DARK_EXPANDED.png) |


## Examples

Regular Calendar

```dart
final _controller = AdvancedCalendarController.today();
// ...
AdvancedCalendar(
    controller: _controller,
)
// ...
```

Custom Date Calendar

```dart
final _controller = AdvancedCalendarController.custom(DateTime(2021, 2, 15));
// ...
final theme = ThemeData.light();

Theme(
  data: theme.copyWith(
    textTheme: theme.textTheme.copyWith(
      subtitle1: Ttheme.textTheme.subtitle1.copyWith(
        fontSize: 16,
        color: theme.accentColor,
      ),
      bodyText1: theme.textTheme.bodyText1.copyWith(
        fontSize: 14,
        color: Colors.black54,
      ),
      bodyText2: theme.textTheme.bodyText1.copyWith(
        fontSize: 12,
        color: Colors.black87,
      ),
    ),
    primaryColor: Colors.red,
    highlightColor: Colors.yellow,
    disabledColor: Colors.green,
  ),
  child: AdvancedCalendar(
    controller: _calendarControllerCustom,
    weekLineHeight: 48.0,
  ),
),
// ...
```

Localized Calendar

Month and week day names follow `locale`. Its date formatting data must be loaded:
`flutter_localizations` does it for the app's supported locales, otherwise call
`initializeDateFormatting` from `package:intl/date_symbol_data_local.dart`.

```dart
AdvancedCalendar(
  controller: _controller,
  locale: Localizations.localeOf(context).toString(), // or e.g. 'de'
  startWeekDay: 1, // Monday
  todayLabel: 'Heute',
)
```

## AdvancedCalendar Parameters
|Parameter|Description|Type|Default|
|:--------|:----------|:---|:------|
|`controller`|Controller that manage calendar state|*AdvancedCalendarController*|required|
|`weekLineHeight`|Height of week line|*double*|32.0|
|`preloadMonthViewAmount`|Amount of months in month view to preload|*int*|13|
|`preloadWeekViewAmount`|Amount of weeks in week view to preload|*int*|21|
|`weeksInMonthViewAmount`|Weeks lines amount in month view|*int*|6|
|`events`|List of DateTime to indicate date|*List<DateTime>*|[]|
|`startWeekDay`|First day of the week: 0 Sunday, 1 Monday, ... 6 Saturday|*int*|null (Sunday)|
|`innerDot`|Show alternative event design in date box|*bool*|false|
|`headerStyle`|Style for `month year` on top left| TextStyle|null|
|`calendarTextStyle`|Style for dates in calendar| TextStyle|null|
|`showNavigationArrows`|Show previous and next arrows in the header|*bool*|false|
|`initiallyExpanded`|Start in the month view (expanded) instead of the week view|*bool*|false|
|`locale`|Locale of the month and week day names, e.g. `'de'`|*String*|null (current `Intl` locale)|
|`todayLabel`|Text of the today button|*String*|'Today'|
