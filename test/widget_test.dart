import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';

import 'package:water_app/app/app.dart';
import 'package:water_app/data/database.dart';
import 'package:water_app/data/providers.dart';

void main() {
  testWidgets('Shows first-run setup', (WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const WaterApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Set up Water'), findsOneWidget);
  });
}
