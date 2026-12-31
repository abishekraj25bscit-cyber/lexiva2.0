import 'package:flutter_test/flutter_test.dart';

import 'package:lexiva/app.dart';

void main() {
  testWidgets('LexivaApp renders initial home screen', (tester) async {
    await tester.pumpWidget(const LexivaApp());
    expect(find.text('LEXIVA'), findsWidgets);
  });
}
