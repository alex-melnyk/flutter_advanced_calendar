import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'controller.dart';
import 'datetime_util.dart';

part 'date_box.dart';
part 'handlebar.dart';
part 'header.dart';
part 'month_view.dart';
part 'month_view_bean.dart';
part 'week_days.dart';
part 'week_view.dart';

/// Advanced Calendar widget.
class AdvancedCalendar extends StatefulWidget {
  const AdvancedCalendar({
    Key? key,
    this.controller,
    this.startWeekDay,
    this.events,
    this.weekLineHeight = 32.0,
    this.preloadMonthViewAmount = 13,
    this.preloadWeekViewAmount = 21,
    this.weeksInMonthViewAmount = 6,
    this.todayStyle,
    this.headerStyle,
    this.onHorizontalDrag,
    this.innerDot = false,
    this.keepLineSize = false,
    this.calendarTextStyle,
    this.showNavigationArrows = false,
    this.initiallyExpanded = false,
    this.locale,
    this.todayLabel = 'Today',
  })  : assert(
          keepLineSize && innerDot ||
              innerDot && !keepLineSize ||
              !innerDot && !keepLineSize,
          'keepLineSize should be used only when innerDot is true',
        ),
        super(key: key);

  /// Calendar selection date controller.
  final AdvancedCalendarController? controller;

  /// Executes on horizontal calendar swipe. Allows to load additional dates.
  final Function(DateTime)? onHorizontalDrag;

  /// Height of week line.
  final double weekLineHeight;

  /// Amount of months in month view to preload.
  final int preloadMonthViewAmount;

  /// Amount of weeks in week view to preload.
  final int preloadWeekViewAmount;

  /// Weeks lines amount in month view.
  final int weeksInMonthViewAmount;

  /// List of points for the week and month
  final List<DateTime>? events;

  /// The first day of the week: 0 is Sunday, 1 is Monday, ... 6 is Saturday.
  /// Sunday when null.
  final int? startWeekDay;

  /// Style of headers date
  final TextStyle? headerStyle;

  /// Style of Today button
  final TextStyle? todayStyle;

  /// Show DateBox event in container.
  final bool innerDot;

  /// Keeps consistent line size for dates
  /// Can't be used without innerDot
  final bool keepLineSize;

  /// Text style for dates in calendar
  final TextStyle? calendarTextStyle;

  /// Show navigation arrows.
  final bool showNavigationArrows;

  /// Whether the calendar starts in the month view (expanded)
  /// instead of the week view (collapsed).
  final bool initiallyExpanded;

  /// Locale of the month and week day names, for example `'de'` or `'uk'`.
  /// When null, the current [Intl] locale is used (`en_US` by default).
  ///
  /// Date formatting data for the locale must be loaded, either by
  /// `flutter_localizations` or by `initializeDateFormatting` from
  /// `package:intl/date_symbol_data_local.dart`.
  final String? locale;

  /// Text of the button that selects today.
  final String todayLabel;

  @override
  _AdvancedCalendarState createState() => _AdvancedCalendarState();
}

class _AdvancedCalendarState extends State<AdvancedCalendar>
    with SingleTickerProviderStateMixin {
  late ValueNotifier<int> _monthViewCurrentPage;
  late AnimationController _animationController;
  late AdvancedCalendarController _controller;
  late double _animationValue;
  late List<ViewRange> _monthRangeList;
  late List<List<DateTime>> _weekRangeList;

  PageController? _monthPageController;
  PageController? _weekPageController;
  Offset? _captureOffset;
  DateTime? _todayDate;
  bool _isWeekPageSyncing = false;

  @override
  void initState() {
    super.initState();

    final monthPageIndex = widget.preloadMonthViewAmount ~/ 2;

    _monthViewCurrentPage = ValueNotifier(monthPageIndex);

    _monthPageController = PageController(
      initialPage: monthPageIndex,
    );

    final weekPageIndex = widget.preloadWeekViewAmount ~/ 2;

    _weekPageController = PageController(
      initialPage: weekPageIndex,
    );

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: widget.initiallyExpanded ? 1.0 : 0.0,
    );

    _animationValue = _animationController.value;

    _controller = widget.controller ?? AdvancedCalendarController.today();
    _todayDate = _controller.value;

    _monthRangeList = List.generate(
      widget.preloadMonthViewAmount,
      (index) => ViewRange.generateDates(
        _todayDate!,
        _todayDate!.month + (index - _monthPageController!.initialPage),
        widget.weeksInMonthViewAmount,
        startWeekDay: widget.startWeekDay,
      ),
    );

    _weekRangeList = _controller.value.generateWeeks(
      widget.preloadWeekViewAmount,
      startWeekDay: widget.startWeekDay,
    );
    _controller.addListener(() {
      _weekRangeList = _controller.value.generateWeeks(
        widget.preloadWeekViewAmount,
        startWeekDay: widget.startWeekDay,
      );
      // The week list was rebuilt around the new date, so this jump is not
      // a user swipe and must not move the month view.
      _isWeekPageSyncing = true;
      _weekPageController!.jumpToPage(widget.preloadWeekViewAmount ~/ 2);
      _isWeekPageSyncing = false;
    });
  }

  /// Narrow week day names in [AdvancedCalendar.locale],
  /// starting from [AdvancedCalendar.startWeekDay].
  List<String> _weekDayNames() {
    final names =
        DateFormat.E(widget.locale).dateSymbols.STANDALONENARROWWEEKDAYS;
    return _controller.value
        .firstDayOfWeek(startWeekDay: widget.startWeekDay)
        .weekDates()
        .map((date) => names[date.weekday % 7])
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: DefaultTextStyle.merge(
        style: theme.textTheme.bodyMedium,
        child: GestureDetector(
          onVerticalDragStart: (details) {
            _captureOffset = details.globalPosition;
          },
          onVerticalDragUpdate: (details) {
            final moveOffset = details.globalPosition;
            final diffY = moveOffset.dy - _captureOffset!.dy;

            _animationController.value =
                _animationValue + diffY / (widget.weekLineHeight * 5);
          },
          onVerticalDragEnd: (details) => _handleFinishDrag(),
          onVerticalDragCancel: _handleFinishDrag,
          child: Container(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<int>(
                  valueListenable: _monthViewCurrentPage,
                  builder: (_, value, __) {
                    return Header(
                      monthDate:
                          _monthRangeList[_monthViewCurrentPage.value].firstDay,
                      onPressed: _handleTodayPressed,
                      dateStyle: widget.headerStyle,
                      todayStyle: widget.todayStyle,
                      locale: widget.locale,
                      todayLabel: widget.todayLabel,
                      child: widget.showNavigationArrows
                          ? Row(
                              children: [
                                IconButton(
                                  iconSize: 16,
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.arrow_back_ios),
                                  onPressed: _handlePrevPressed,
                                ),
                                IconButton(
                                  iconSize: 16,
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.arrow_forward_ios),
                                  onPressed: _handleNextPressed,
                                ),
                              ],
                            )
                          : null,
                    );
                  },
                ),
                WeekDays(
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.hintColor,
                  ),
                  keepLineSize: widget.keepLineSize,
                  weekNames: _weekDayNames(),
                ),
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (_, __) {
                    final height = Tween<double>(
                      begin: widget.weekLineHeight,
                      end:
                          widget.weekLineHeight * widget.weeksInMonthViewAmount,
                    ).transform(_animationController.value);
                    return SizedBox(
                      height: height,
                      child: ValueListenableBuilder<DateTime>(
                        valueListenable: _controller,
                        builder: (_, selectedDate, __) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              IgnorePointer(
                                ignoring: _animationController.value == 0.0,
                                child: Opacity(
                                  opacity: Tween<double>(
                                    begin: 0.0,
                                    end: 1.0,
                                  ).evaluate(_animationController),
                                  child: PageView.builder(
                                    onPageChanged: (pageIndex) {
                                      if (pageIndex ==
                                          _monthViewCurrentPage.value) {
                                        return;
                                      }
                                      if (widget.onHorizontalDrag != null) {
                                        widget.onHorizontalDrag!(
                                          _monthRangeList[pageIndex].firstDay,
                                        );
                                      }
                                      _monthViewCurrentPage.value = pageIndex;
                                    },
                                    controller: _monthPageController,
                                    physics: _animationController.value == 1.0
                                        ? const AlwaysScrollableScrollPhysics()
                                        : const NeverScrollableScrollPhysics(),
                                    itemCount: _monthRangeList.length,
                                    itemBuilder: (_, pageIndex) {
                                      return MonthView(
                                        innerDot: widget.innerDot,
                                        monthView: _monthRangeList[pageIndex],
                                        todayDate: _todayDate,
                                        selectedDate: selectedDate,
                                        weekLineHeight: widget.weekLineHeight,
                                        weeksAmount:
                                            widget.weeksInMonthViewAmount,
                                        onChanged: _handleDateChanged,
                                        events: widget.events,
                                        keepLineSize: widget.keepLineSize,
                                        textStyle: widget.calendarTextStyle,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              ValueListenableBuilder<int>(
                                valueListenable: _monthViewCurrentPage,
                                builder: (_, pageIndex, __) {
                                  final index = selectedDate.findWeekIndex(
                                    _monthRangeList[_monthViewCurrentPage.value]
                                        .dates,
                                  );
                                  final offset = index /
                                          (widget.weeksInMonthViewAmount - 1) *
                                          2 -
                                      1.0;
                                  return Align(
                                    alignment: Alignment(0.0, offset),
                                    child: IgnorePointer(
                                      ignoring:
                                          _animationController.value == 1.0,
                                      child: Opacity(
                                        opacity: Tween<double>(
                                          begin: 1.0,
                                          end: 0.0,
                                        ).evaluate(_animationController),
                                        child: SizedBox(
                                          height: widget.weekLineHeight,
                                          child: PageView.builder(
                                            onPageChanged:
                                                _handleWeekPageChanged,
                                            controller: _weekPageController,
                                            itemCount: _weekRangeList.length,
                                            physics: _closeMonthScroll(),
                                            itemBuilder: (context, index) {
                                              return WeekView(
                                                innerDot: widget.innerDot,
                                                dates: _weekRangeList[index],
                                                selectedDate: selectedDate,
                                                lineHeight:
                                                    widget.weekLineHeight,
                                                onChanged:
                                                    _handleWeekDateChanged,
                                                events: widget.events,
                                                keepLineSize:
                                                    widget.keepLineSize,
                                                textStyle:
                                                    widget.calendarTextStyle,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
                HandleBar(
                  onPressed: () async {
                    await _animationController.forward();
                    _animationValue = 1.0;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _monthPageController!.dispose();
    _monthViewCurrentPage.dispose();

    if (widget.controller == null) {
      _controller.dispose();
    }

    super.dispose();
  }

  void _handleWeekDateChanged(DateTime date) {
    _handleDateChanged(date);

    _showMonthPage(_monthPageIndexOf(date));
  }

  void _handleWeekPageChanged(int weekPageIndex) {
    if (_isWeekPageSyncing) {
      return;
    }

    final week = _weekRangeList[weekPageIndex];
    final selectedDate = _controller.value;
    final monthDate = week.any((date) => date.isSameDate(selectedDate))
        ? selectedDate
        : week.first;
    final pageIndex = _monthPageIndexOf(monthDate);

    if (pageIndex < 0) {
      return;
    }

    if (widget.onHorizontalDrag != null) {
      widget.onHorizontalDrag!(_monthRangeList[pageIndex].firstDay);
    }

    _showMonthPage(pageIndex);
  }

  /// Index of the month page that shows the month of [date], or -1.
  int _monthPageIndexOf(DateTime date) {
    return _monthRangeList.indexWhere(
      (monthRange) =>
          monthRange.firstDay.year == date.year &&
          monthRange.firstDay.month == date.month,
    );
  }

  /// Shows month page [pageIndex] in the header and in the month view, so
  /// the month view opens on the month the week view was showing.
  void _showMonthPage(int pageIndex) {
    if (pageIndex < 0) {
      return;
    }

    _monthViewCurrentPage.value = pageIndex;

    final monthPageController = _monthPageController!;
    if (monthPageController.hasClients &&
        monthPageController.page?.round() != pageIndex) {
      monthPageController.jumpToPage(pageIndex);
    }
  }

  void _handleDateChanged(DateTime date) {
    _controller.value = date;
  }

  void _handleFinishDrag() async {
    _captureOffset = null;

    if (_animationController.value > 0.5) {
      await _animationController.forward();
      _animationValue = 1.0;
    } else {
      await _animationController.reverse();
      _animationValue = 0.0;
    }
  }

  void _handleTodayPressed() {
    _controller.value = DateTime.now().toZeroTime();

    _monthPageController!.jumpToPage(widget.preloadMonthViewAmount ~/ 2);
    _weekPageController!.jumpToPage(widget.preloadWeekViewAmount ~/ 2);
  }

  void _handlePrevPressed() {
    final isMonthView = _animationController.value >= 0.5;

    if (isMonthView) {
      _monthPageController?.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _weekPageController?.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleNextPressed() {
    final isMonthView = _animationController.value >= 0.5;

    if (isMonthView) {
      _monthPageController!.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _weekPageController!.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  ScrollPhysics _closeMonthScroll() {
    if ((_monthViewCurrentPage.value ==
            (widget.preloadMonthViewAmount ~/ 2) + 3 ||
        _monthViewCurrentPage.value ==
            (widget.preloadMonthViewAmount ~/ 2) - 3)) {
      return const NeverScrollableScrollPhysics();
    } else {
      return const AlwaysScrollableScrollPhysics();
    }
  }
}
