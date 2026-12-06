import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_customer/main.dart';

void main() {
  testWidgets('Smoke test inisialisasi aplikasi Bengkel Customer', (WidgetTester tester) async {
    await tester.pumpWidget(const BengkelCustomerApp());
    expect(find.byType(BengkelCustomerApp), findsOneWidget);
  });
}
