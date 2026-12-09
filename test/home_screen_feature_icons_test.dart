import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/screens/home_screen.dart';

void main() {
  testWidgets('WhatsApp Business feature uses a chat bubble with a B mark', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('WhatsApp Business'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.chat_bubble_fill), findsOneWidget);
    expect(find.text('B'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
