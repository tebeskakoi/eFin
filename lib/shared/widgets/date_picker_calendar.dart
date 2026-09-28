import 'package:efin/core/theme/app_colors.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  final _hourController = TextEditingController();
  final _minuteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate ?? DateTime.now();
    _selectedDay = initial;
    _focusedDay = initial;
    _hourController.text = initial.hour.toString().padLeft(2, '0');
    _minuteController.text = initial.minute.toString().padLeft(2, '0');
    _hourController.addListener(_onTimeChanged);
    _minuteController.addListener(_onTimeChanged);
  }

  @override
  void dispose() {
    _hourController.removeListener(_onTimeChanged);
    _minuteController.removeListener(_onTimeChanged);
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _onTimeChanged() {
    final hours = int.tryParse(_hourController.text) ?? 0;
    final minutes = int.tryParse(_minuteController.text) ?? 0;

    setState(() {
      _selectedDay = DateTime(
        _selectedDay.year,
        _selectedDay.month,
        _selectedDay.day,
        hours.clamp(0, 23),
        minutes.clamp(0, 59),
      );
    });

    widget.onDateChanged?.call(_selectedDay);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s3,
      children: [
        Text(
          "Дата и время",
          style: AppTypography.textBodyLargeBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        Container(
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
        ),
        Row(
          children: [
            Expanded(
              child: AppInput(
                hintText: 'Часы',
                isCenter: true,
                controller: _hourController,
                keyboardType: TextInputType.number,
                maxLines: 1,
                maxLength: 2,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
              )
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
              child: Text(':', style: AppTypography.textBodyLargeBold),
            ),
            Expanded(
              child: AppInput(
                hintText: 'Минуты',
                controller: _minuteController,
                isCenter: true,
                keyboardType: TextInputType.number,
                maxLines: 1,
                maxLength: 2,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
              )
            ),
          ],
        )
      ]
    );
  }
}