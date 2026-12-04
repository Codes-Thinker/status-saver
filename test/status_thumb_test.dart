import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/models/status_item.dart';
import 'package:watsapp_status_sever/widgets/status_grid_item.dart';

void main() {
  testWidgets('shows a video placeholder and VIDEO badge for missing media', (
    tester,
  ) async {
    final item = _videoStatus('missing-video.mp4');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 220,
            child: StatusGridItem(
              item: item,
              isSelected: false,
              isSelectionMode: false,
              onTap: () {},
              onLongPress: () {},
              onSelectToggle: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VIDEO'), findsOneWidget);
    expect(find.byIcon(Icons.videocam_outlined), findsOneWidget);
  });
}

StatusItem _videoStatus(String path) {
  return StatusItem(
    id: path,
    fileName: 'video.mp4',
    path: path,
    type: MediaType.video,
    source: StatusSource.whatsapp,
    date: '',
    size: '',
  );
}
