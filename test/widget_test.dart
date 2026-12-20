import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/app.dart';

void main() {
  testWidgets('shows viewer empty state before an image is opened', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const OivApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Picasa++'), findsOneWidget);
    expect(find.text('Open image'), findsOneWidget);
    expect(find.textContaining('No frills image viewer'), findsOneWidget);
  });
}
