import 'package:escrow_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts on the login route when nobody is signed in',
      (WidgetTester tester) async {
    await tester.pumpWidget(const EscrowApp());
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('coming with issue #6'), findsOneWidget);
  });
}
