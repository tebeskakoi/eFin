import 'package:fintuck/app/my_app.dart';
import 'package:fintuck/shared/widgets/layout/app_fab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the funds screen and transaction form', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Фонды'), findsOneWidget);
    expect(find.text('Активные фонды'), findsOneWidget);

    await tester.tap(find.byType(AppFab));
    await tester.pumpAndSettle();

    expect(find.text('Создание операции'), findsOneWidget);
    expect(find.text('Расход'), findsOneWidget);
    expect(find.text('Доход'), findsOneWidget);
  });
}
