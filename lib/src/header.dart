part of 'widget.dart';

class Header extends StatelessWidget {
  const Header({
    Key? key,
    required this.monthDate,
    this.margin = const EdgeInsets.only(
      left: 16.0,
      right: 8.0,
      top: 4.0,
      bottom: 4.0,
    ),
    this.onPressed,
    this.dateStyle,
    this.todayStyle,
    this.locale,
    this.todayLabel = 'Today',
    this.child,
  }) : super(key: key);

  final DateTime monthDate;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onPressed;
  final TextStyle? dateStyle;
  final TextStyle? todayStyle;

  /// Locale of the month name. The current [Intl] locale when null.
  final String? locale;

  /// Text of the today button.
  final String todayLabel;

  /// The child to display in the header (for navigation arrows).
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: margin,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        DateFormat.yMMMM(locale).format(monthDate),
                        style: dateStyle ?? theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (child != null) child!,
                  ],
                ),
              ),
              // A long today label may take up to a third of the header.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth / 3,
                ),
                child: InkWell(
                  onTap: onPressed,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(4.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 4.0,
                    ),
                    child: Text(
                      todayLabel,
                      style: todayStyle ?? theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
