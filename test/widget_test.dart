import 'package:flutter_test/flutter_test.dart';
import 'package:renju_solver/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const RenjuSolverApp());
    expect(find.text('連珠 四追いソルバー'), findsOneWidget);
  });
}
