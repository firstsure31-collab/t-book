import 'package:flutter_test/flutter_test.dart';
import 'package:t_book/main.dart';

void main() {
  testWidgets('T.BOOK home screen renders', (tester) async {
    await tester.pumpWidget(const TBookApp());

    expect(find.text('t.book'), findsOneWidget);
    expect(find.text('The good stuff'), findsOneWidget);
  });
}
