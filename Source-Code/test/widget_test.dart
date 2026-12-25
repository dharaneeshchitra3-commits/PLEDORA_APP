import 'package:flutter_test/flutter_test.dart';
import 'package:pledora/main.dart';

void main() {
  testWidgets('PLEDORA app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PledoraApp());
    expect(find.text('PLEDORA'), findsWidgets);
  });
}
