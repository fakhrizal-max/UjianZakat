
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kalkulator_zakat/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Kalkulator Zakat berhasil ditampilkan', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ZakatApp());

    expect(find.text('Kalkulator Zakat'), findsOneWidget);
    expect(find.text('Mulai Perhitungan'), findsOneWidget);
  });
}
