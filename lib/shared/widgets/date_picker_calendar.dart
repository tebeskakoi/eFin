import 'package:efin/core/theme/app_colors.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class DatePickerCalendar extends StatefulWidget {
  final DateTime? initialDate;

  final ValueChanged<DateTime>? onDateChanged;

  const DatePickerCalendar({
    super.key,
    this.initialDate,
    this.onDateChanged,
  });

  @override
  State<DatePickerCalendar> createState() => _DatePickerCalendarState();
}

class _DatePickerCalendarState extends State<DatePickerCalendar> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _format = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate ?? DateTime.now();
    _selectedDay = initial;
    _focusedDay = initial;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgBlocks,
        borderRadius: AppRadii.smAll,
      ),
      padding: EdgeInsets.only(
        right: AppSpacing.s4,
        left: AppSpacing.s4,
        bottom: AppSpacing.s4,
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(1995, 10, 27),
        lastDay: DateTime.now(),
        focusedDay: _focusedDay,
        currentDay: DateTime.now(),
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

        calendarFormat: _format,
        startingDayOfWeek: StartingDayOfWeek.monday,
        sixWeekMonthsEnforced: true,
        headerVisible: true,
        daysOfWeekVisible: true,
        weekNumbersVisible: false,
        shouldFillViewport: false,
        rowHeight: 30,
        daysOfWeekHeight: 30,

        pageJumpingEnabled: true,
        pageAnimationEnabled: true,

        locale: 'ru_RU',

        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          widget.onDateChanged?.call(selectedDay);
        },
        onHeaderTapped: (_) {
          setState(() {
            _format = _format == CalendarFormat.week
                ? CalendarFormat.month
                : CalendarFormat.week;
          });
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },

        headerStyle: HeaderStyle(
          titleCentered: true,
          titleTextFormatter: (date, locale) {
            final month = DateFormat.MMMM('ru_RU').format(date);
            final year = DateFormat('y', 'ru_RU').format(date);
            return '$month $year';
          },
          titleTextStyle: AppTypography.textH3,
          formatButtonVisible: false,
          leftChevronIcon: const Icon(
            Icons.west_rounded,
            size: 24,
            color: AppColors.textPrimary,
          ),
          rightChevronIcon: const Icon(
            Icons.east_rounded,
            size: 24,
            color: AppColors.textPrimary,
          ),
          leftChevronVisible: true,
          rightChevronVisible: true,
          leftChevronPadding: EdgeInsets.zero,
          rightChevronPadding: EdgeInsets.zero,
          leftChevronMargin: EdgeInsets.only(left: AppSpacing.s8),
          rightChevronMargin: EdgeInsets.only(right: AppSpacing.s8),
        ),
        calendarStyle: CalendarStyle(
          cellMargin: EdgeInsets.symmetric(
            vertical: AppSpacing.s1,
            horizontal: AppSpacing.s2,
          ),
          cellPadding: EdgeInsets.zero,
          cellAlignment: AlignmentGeometry.center,

          isTodayHighlighted: true,
          todayTextStyle: AppTypography.textBodyBold,
          todayDecoration: const BoxDecoration(shape: BoxShape.circle),
          selectedTextStyle: AppTypography.textBodyBold,
          selectedDecoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          defaultTextStyle: AppTypography.textBody,
          outsideDaysVisible: true,
          disabledTextStyle: AppTypography.textBody.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: AppTypography.textBodyBold,
          weekendStyle: AppTypography.textBodyBold,
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) => Center(
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              child: Text('${day.day}', style: AppTypography.textBody),
            ),
          ),
          selectedBuilder: (context, day, focusedDay) => Center(
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${day.day}',
                style: AppTypography.textBodyBold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}