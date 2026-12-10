// Widget test sederhana: memastikan CoffeeShopApp me-build tanpa crash.

import 'package:flutter_test/flutter_test.dart';
import 'package:coffeeshop_flutter/main.dart';

void main() {
  testWidgets('App boots to splash screen', (WidgetTester tester) async {
    // Build app dan pump satu frame -> SplashScreen tampil.
    await tester.pumpWidget(const CoffeeShopApp());
    expect(find.text('CoffeeShop'), findsOneWidget);

    // SplashScreen memakai Future.delayed(2 detik); advance fake-time supaya
    // timer selesai (jangan pakai pumpAndSettle karena progress indicator tak
    // berhingga). Dengan begitu tidak ada timer pending saat test berakhir.
    await tester.pump(const Duration(seconds: 3));
  });
}
