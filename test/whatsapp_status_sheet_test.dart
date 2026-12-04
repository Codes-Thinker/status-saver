import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/services/whatsapp_target_service.dart';
import 'package:watsapp_status_sever/widgets/whatsapp_status_sheet.dart';

void main() {
  const whatsapp = WhatsAppTarget(
    packageName: 'com.whatsapp',
    name: 'WhatsApp',
    type: WhatsAppTargetType.personal,
  );
  const business = WhatsAppTarget(
    packageName: 'com.whatsapp.w4b',
    name: 'Business',
    type: WhatsAppTargetType.business,
  );

  test('filters package results to installed WhatsApp apps only', () {
    final targets = WhatsAppTargetService.filterInstalledPackages([
      'com.whatsapp.w4b',
      'com.other.app',
      'com.whatsapp',
    ]);

    expect(targets.map((target) => target.name), ['WhatsApp', 'Business']);
    expect(
      WhatsAppTargetService.filterInstalledPackages(['com.other.app']),
      isEmpty,
    );
  });

  testWidgets('shows only installed app cards', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: WhatsAppStatusSheet(
            targets: [business],
            onSelected: _ignoreTarget,
          ),
        ),
      ),
    );

    expect(find.text('Share to Status'), findsOneWidget);
    expect(find.text('WhatsApp Business'), findsOneWidget);
    expect(find.text('WhatsApp'), findsNothing);
  });

  testWidgets('shows both apps side by side when both are installed', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: WhatsAppStatusSheet(
            targets: [whatsapp, business],
            onSelected: _ignoreTarget,
          ),
        ),
      ),
    );

    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('WhatsApp Business'), findsOneWidget);
  });
}

void _ignoreTarget(WhatsAppTarget target) {}
