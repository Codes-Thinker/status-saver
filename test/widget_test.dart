import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/main.dart';

void main() {
  testWidgets('shows the splash screen on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const StatusSaverApp());

    expect(find.text('Status Saver'), findsOneWidget);
    expect(find.text('Save • Organize • Create'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
