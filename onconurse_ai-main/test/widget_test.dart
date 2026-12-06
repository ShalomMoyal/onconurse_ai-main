import 'package:flutter_test/flutter_test.dart';
import 'package:onconurse_ai/app.dart';

void main() {
  testWidgets('shows lock screen then opens the home screen', (tester) async {
    await tester.pumpWidget(const OncoNurseApp());

    expect(find.text('OncoNurse AI'), findsOneWidget);
    expect(find.text('כניסה מאובטחת (הדגמה)'), findsOneWidget);

    await tester.tap(find.text('כניסה מאובטחת (הדגמה)'));
    await tester.pumpAndSettle();

    expect(find.text('מה תרצי לעשות?'), findsOneWidget);
    expect(find.text('שאלי את העוזר'), findsOneWidget);
  });
}
