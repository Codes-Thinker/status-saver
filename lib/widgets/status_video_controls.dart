import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StatusVideoControls extends StatefulWidget {
  final VideoPlayerController controller;

  const StatusVideoControls({super.key, required this.controller});

  @override
  State<StatusVideoControls> createState() => _StatusVideoControlsState();
}

class _StatusVideoControlsState extends State<StatusVideoControls> {
  double? _dragPositionMilliseconds;

  Future<void> _seekTo(double positionMilliseconds) async {
    if (!mounted) return;

    final value = widget.controller.value;
    final durationMilliseconds = value.duration.inMilliseconds;
    if (!value.isInitialized || durationMilliseconds <= 0) return;

    final safePosition = positionMilliseconds.round().clamp(
      0,
      durationMilliseconds,
    );
    try {
      await widget.controller.seekTo(Duration(milliseconds: safePosition));
    } catch (error, stackTrace) {
      debugPrint('Could not seek status video: $error\n$stackTrace');
    }
  }

  Future<void> _togglePlayback() async {
    final value = widget.controller.value;
    if (!mounted || !value.isInitialized) return;

    try {
      if (value.isPlaying) {
        await widget.controller.pause();
      } else {
        await widget.controller.play();
      }
    } catch (error, stackTrace) {
      debugPrint('Could not control status video: $error\n$stackTrace');
    }
  }

  String _formatTime(Duration duration) {
    final totalSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        final durationMilliseconds = value.duration.inMilliseconds;
        final canSeek = value.isInitialized && durationMilliseconds > 0;
        final sliderMaximum = canSeek ? durationMilliseconds.toDouble() : 1.0;
        final positionMilliseconds =
            _dragPositionMilliseconds ??
            (canSeek
                ? value.position.inMilliseconds.toDouble().clamp(
                    0.0,
                    sliderMaximum,
                  )
                : 0.0);
        final sliderValue = positionMilliseconds.clamp(0.0, sliderMaximum);

        return Container(
          width: double.infinity,
          color: AppColors.surfaceCard,
          padding: EdgeInsets.fromLTRB(
            r.horizontalPadding,
            r.dp(2),
            r.horizontalPadding,
            r.dp(6),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: r.dp(3),
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: AppColors.primary,
                  overlayColor: AppColors.primary.withValues(alpha: 0.12),
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: r.dp(6),
                  ),
                  overlayShape: RoundSliderOverlayShape(
                    overlayRadius: r.dp(12),
                  ),
                ),
                child: Slider(
                  min: 0,
                  max: sliderMaximum,
                  value: sliderValue,
                  onChangeStart: canSeek
                      ? (position) =>
                            setState(() => _dragPositionMilliseconds = position)
                      : null,
                  onChanged: canSeek
                      ? (position) =>
                            setState(() => _dragPositionMilliseconds = position)
                      : null,
                  onChangeEnd: canSeek
                      ? (position) {
                          setState(() => _dragPositionMilliseconds = null);
                          _seekTo(position);
                        }
                      : null,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: value.isPlaying ? 'Pause video' : 'Play video',
                    onPressed: value.isInitialized ? _togglePlayback : null,
                    color: AppColors.primary,
                    iconSize: r.dp(30),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      value.isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_filled_rounded,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_formatTime(Duration(milliseconds: sliderValue.round()))} '
                    '/ ${_formatTime(value.duration)}',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: r.sp(13),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
