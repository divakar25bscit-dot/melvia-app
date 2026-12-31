import 'package:flutter_test/flutter_test.dart';

import 'package:melvia/app.dart';

void main() {
  testWidgets('Melvia splash screen renders and transitions to home', (
    tester,
  ) async {
    await tester.pumpWidget(const MelviaApp());

    expect(find.text('Melvia'), findsOneWidget);
    expect(find.text('Designed for clarity and harmony'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Melvia'), findsOneWidget);
    expect(find.text('Brand Palette'), findsOneWidget);
  });
}
