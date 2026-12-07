import 'package:flutter_test/flutter_test.dart';

import 'package:week13_app/main.dart';

void main() {
  testWidgets('Loads Brick Breaker Game page', (WidgetTester tester) async {
    await tester.pumpWidget(const BrickBreakerApp());

    expect(find.text('벽돌깨기 게임'), findsOneWidget);
    expect(find.text('점수: 0'), findsOneWidget);
    expect(find.textContaining('화면을 탭하여 게임 시작'), findsOneWidget);
  });
}
