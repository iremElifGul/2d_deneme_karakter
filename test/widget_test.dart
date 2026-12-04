import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dikis_payi/core/save/save_service.dart';
import 'package:dikis_payi/main.dart';

void main() {
  testWidgets('Dikiş Payı boots into Character Creator on first launch',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const DikisPayiApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Karakterini Yarat'), findsOneWidget);
  });
}
