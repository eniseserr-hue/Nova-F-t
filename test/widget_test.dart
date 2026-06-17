import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:nova_fit/app.dart';
import 'package:nova_fit/providers/app_state.dart';

void main() {
  testWidgets('NOVA FIT opens onboarding on first launch', (WidgetTester tester) async {
    final state = AppState();
    state.isReady = true;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const NovaFitApp(),
      ),
    );

    expect(find.text('NOVA FIT'), findsWidgets);
    expect(find.text('Hoş geldin'), findsOneWidget);
    expect(find.text('BAŞLA'), findsOneWidget);
  });
}
