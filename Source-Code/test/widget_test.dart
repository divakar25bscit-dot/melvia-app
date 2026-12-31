import 'package:flutter_test/flutter_test.dart';

import 'package:melvia/app.dart';

void main() {
  testWidgets('Melvia app renders home screen', (tester) async {
    await tester.pumpWidget(const MelviaApp());

    expect(find.text('Melvia'), findsOneWidget);
    expect(find.text('Welcome to Melvia'), findsOneWidget);
  });
}
