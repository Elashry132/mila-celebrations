import 'package:flutter_test/flutter_test.dart';
import 'package:mila_celebrations/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MilaCelebrationsApp());
    expect(find.byType(MilaCelebrationsApp), findsOneWidget);
  });
}
