import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'package:watsapp_status_sever/widgets/status_video_controls.dart';

void main() {
  testWidgets('shows video position and duration below the seek slider', (
    tester,
  ) async {
    final controller = VideoPlayerController.file(File('status.mp4'))
      ..value = const VideoPlayerValue(
        duration: Duration(seconds: 30),
        position: Duration(seconds: 12),
        size: Size(640, 360),
        isInitialized: true,
        isPlaying: true,
      );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StatusVideoControls(controller: controller)),
      ),
    );

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.value, 12000);
    expect(slider.max, 30000);
    expect(find.text('00:12 / 00:30'), findsOneWidget);
    expect(find.byTooltip('Pause video'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await controller.dispose();
  });

  testWidgets('disables seeking when duration is unavailable', (tester) async {
    final controller = VideoPlayerController.file(File('status.mp4'))
      ..value = const VideoPlayerValue(
        duration: Duration.zero,
        isInitialized: true,
      );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StatusVideoControls(controller: controller)),
      ),
    );

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.onChanged, isNull);
    expect(find.text('00:00 / 00:00'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await controller.dispose();
  });
}
