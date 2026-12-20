import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_mobile/main.dart';

void main() {
  testWidgets('SIGAP app dapat ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(const SigapApp());

    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
