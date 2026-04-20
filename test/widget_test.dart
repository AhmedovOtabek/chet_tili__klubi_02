import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chet_tili_klubi/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows onboarding when no name is saved', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ChetTiliKlubiApp());
    await tester.pumpAndSettle();

    expect(find.text('Chet Tili Klubi'), findsOneWidget);
    expect(find.text('Davom etish'), findsOneWidget);
  });
}
