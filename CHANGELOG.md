## Unreleased

* Fix a crash when `events` is not set.
* Fix the month view opening on the wrong month after swiping or tapping in the week view (#40).
* Add `initiallyExpanded` to start the calendar in the month view (#41).
* Add `locale` for month and week day names, and `todayLabel` (#34, #39).
* Fix `startWeekDay` values other than 1: a week and a month grid now always contain the given date.
* Allow intl 0.20, which `flutter_localizations` needs on current Flutter.
* Fix the initial date of `AdvancedCalendarController(date)` not being shown as selected.
* Replace the deprecated `FontWeight.index`.
* Fix header overflow on narrow screens and with a long `todayLabel`: both texts now end with an ellipsis.

## 1.4.3

* Dependency updated.

## 1.4.2

* Arrow keys navigation added.

## 1.4.1

* Downgrade intl to ^0.18.0

## 1.4.0

* Add material 3 support using titleMedium, bodyLarge, and bodyMedium, instead of subtitle1, bodyText1, and bodyText2.
* Fix dependencies versions.

## 1.3.0

* Refactor keepLineSize to have consistent calendar's date size
* Rename dateStyle to headerStyle
* Add calendarTextStyle
 
## 1.2.1

* Add new consistent line size view option

## 1.2.0

* Update flutter_lints to 2.0.1

## 1.1.5

* Fix dates color for week view.

## 1.1.4

* Dot indicator on specified dates added.

## 1.1.3

* Add `Function(DateTime)? onHorizontalDrag` parameter. It passes back viewable month and allows to load events for this month.

## 1.1.2

* Fix events comparison
* Add ability to style text

## 1.1.1

* Week swiping fixed
* Tap on Today for week view fixed

## 1.1.0

* Dots indicator feature implemented.

## 1.0.1+1

* LICENSE CHANGED.

## 1.0.1

* Week line height fixed.
* Theme support improvement.
* Theme example added.

## 1.0.0

* Null-Safety migrated.

## 0.0.6

* Documentation improvements.

## 0.0.5

* API provided, docs improvement.

## 0.0.4

* Custom date initialization fixed.

## 0.0.3

* Week & month view switching with date selection fixed.

## 0.0.2

* Switch between month and week views.

## 0.0.1+2

* Code formatted.

## 0.0.1+1

* Readme updated.

## 0.0.1

* Basic functionality implemented.
