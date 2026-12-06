import 'package:flutter_test/flutter_test.dart';
import 'package:manajemntuang/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PersonalFinanceApp());
    expect(find.byType(PersonalFinanceApp), findsOneWidget);
  });
}
