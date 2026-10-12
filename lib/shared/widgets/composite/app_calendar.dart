import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class AppCalendar extends StatefulWidget {
  const AppCalendar({super.key, this.initialDate, this.onDateChanged});

  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateChanged;

  @override
  State<AppCalendar> createState() => _AppCalendarState();
}

class _AppCalendarState extends State<AppCalendar> {
  static final _calendarFirstDay = DateTime.utc(1995, 10, 27);
  static final _monthFormat = DateFormat.MMMM('ru_RU');

  late DateTime _focusedDay;
  late DateTime _selectedDay;
  late final DateTime _today;
  CalendarFormat _format = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now();
    final initial = widget.initialDate ?? _today;
    _selectedDay = initial;
    _focusedDay = initial;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceDefault,
        borderRadius: AppRadii.smAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s32)
            .copyWith(bottom: AppSpacing.s16),
        child: TableCalendar(
          firstDay: _calendarFirstDay,
          lastDay: _today,
          focusedDay: _focusedDay,
          currentDay: _today,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          calendarFormat: _format,
          startingDayOfWeek: StartingDayOfWeek.monday,
          sixWeekMonthsEnforced: true,
          rowHeight: AppSizes.calendarCellSize,
          daysOfWeekHeight: AppSizes.calendarCellSize,
          pageJumpingEnabled: true,
          locale: 'ru_RU',
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = DateTime(
                selectedDay.year,
                selectedDay.month,
                selectedDay.day,
                _selectedDay.hour,
                _selectedDay.minute,
              );
              _focusedDay = focusedDay;
            });
            widget.onDateChanged?.call(_selectedDay);
          },
          onHeaderTapped: (_) {
            setState(() {
              _format = _format == CalendarFormat.week
                  ? CalendarFormat.month
                  : CalendarFormat.week;
            });
          },
          onPageChanged: (day) => _focusedDay = day,
          headerStyle: HeaderStyle(
            titleCentered: true,
            titleTextFormatter: (date, _) =>
                '${_monthFormat.format(date)} ${date.year}',
            titleTextStyle: AppTypography.textH3,
            formatButtonVisible: false,
            leftChevronIcon: Icon(
              Icons.west_rounded,
              size: AppSizes.mediumIconSize,
              color: colors.textPrimary,
            ),
            rightChevronIcon: Icon(
              Icons.east_rounded,
              size: AppSizes.mediumIconSize,
              color: colors.textPrimary,
            ),
            leftChevronPadding: EdgeInsets.zero,
            rightChevronPadding: EdgeInsets.zero,
          ),
          calendarStyle: CalendarStyle(
            cellMargin: const EdgeInsets.symmetric(
              vertical: AppSpacing.s4,
              horizontal: AppSpacing.s8,
            ),
            todayTextStyle: AppTypography.textBodyBold,
            todayDecoration: const BoxDecoration(shape: BoxShape.circle),
            selectedTextStyle: AppTypography.textBodyBold,
            selectedDecoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
            defaultTextStyle: AppTypography.textBody,
            disabledTextStyle: AppTypography.textBody.copyWith(
              color: colors.textSecondary,
            ),
          ),
          daysOfWeekStyle: const DaysOfWeekStyle(
            weekdayStyle: AppTypography.textBodyBold,
            weekendStyle: AppTypography.textBodyBold,
          ),
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, focusedDay) => Center(
              child: Container(
                width: AppSizes.calendarCellSize,
                height: AppSizes.calendarCellSize,
                alignment: Alignment.center,
                child: AppText('${day.day}'),
              ),
            ),
            selectedBuilder: (context, day, focusedDay) => Center(
              child: Container(
                width: AppSizes.calendarCellSize,
                height: AppSizes.calendarCellSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: AppText('${day.day}', style: AppTypography.textBodyBold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
