import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_editro_data.dart';
import 'package:watsapp_status_sever/models/status_template.dart';
import 'package:watsapp_status_sever/services/status_export_service.dart';
import 'package:watsapp_status_sever/services/status_permission_service.dart';
import 'package:watsapp_status_sever/services/whatsapp_target_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/app_durations.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_editor_panel.dart';
import 'package:watsapp_status_sever/widgets/status_preview_card.dart';
import 'package:watsapp_status_sever/widgets/status_permission_dialog.dart';
import 'package:watsapp_status_sever/widgets/whatsapp_status_sheet.dart';

class CreateStatusScreen extends StatefulWidget {
  final StatusTemplate? initialTemplate;

  const CreateStatusScreen({super.key, this.initialTemplate});

  @override
  State<CreateStatusScreen> createState() => _CreateStatusScreenState();
}

class _CreateStatusScreenState extends State<CreateStatusScreen> {
  final GlobalKey _previewKey = GlobalKey();
  final StatusExportService _export = StatusExportService();
  final StatusPermissionService _statusPermissionService =
      StatusPermissionService();
  final WhatsAppTargetService _whatsAppTargetService = WhatsAppTargetService();

  late final TextEditingController _controller;
  StatusEditorTab _activeTab = StatusEditorTab.text;
  bool _busy = false;

  int _fontIndex = 0;
  Color _textColor = Colors.white;
  int _bgIndex = 0;
  double _scale = 1.0;

  late final List<List<Color>> _backgrounds = _buildBackgrounds();

  List<List<Color>> _buildBackgrounds() {
    final template = widget.initialTemplate;
    if (template != null && template.colors.length >= 2) {
      final firstTwo = [template.colors[0], template.colors[1]];
      return [firstTwo, ...kStatusBackgrounds.take(9)];
    }
    return kStatusBackgrounds;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTemplate?.text.replaceAll('\n', ' ') ?? '';
    _controller = TextEditingController(text: initial);
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text), duration: kSnackBarDuration));
  }

  Rect? _shareOrigin() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _runExport(Future<StatusExportResult> Function() action) async {
    if (_busy) return;
    if (_controller.text.trim().isEmpty) {
      _msg('Write some text first');
      return;
    }

    setState(() => _busy = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    _msg(result.message);
  }

  Future<void> _postStatus() async {
    if (_busy) return;
    if (_controller.text.trim().isEmpty) {
      _msg('Write some text first');
      return;
    }

    setState(() => _busy = true);
    late final StatusAccess access;
    try {
      access = await requestStatusFolderAccess(
        context,
        permissionService: _statusPermissionService,
        promptKind: StatusPermissionPromptKind.postToStatus,
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Could not check status permission before posting: '
        '$error\n$stackTrace',
      );
      if (!mounted) return;
      setState(() => _busy = false);
      _msg('Could not check status access.');
      return;
    }
    if (!mounted) return;
    if (access != StatusAccess.granted) {
      setState(() => _busy = false);
      if (access == StatusAccess.unsupported) {
        _msg('Posting to WhatsApp is available on Android only.');
      }
      return;
    }

    late final List<WhatsAppTarget> targets;
    try {
      targets = await _whatsAppTargetService.getInstalledTargets();
    } catch (error, stackTrace) {
      debugPrint(
        'Could not check installed WhatsApp apps: $error\n$stackTrace',
      );
      if (!mounted) return;
      setState(() => _busy = false);
      _msg(
        error is UnsupportedError
            ? 'Posting to WhatsApp is available on Android only.'
            : 'Could not check installed WhatsApp apps.',
      );
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);

    if (targets.isEmpty) {
      _msg(
        'WhatsApp is not installed. Install WhatsApp or WhatsApp Business to post a status.',
      );
      return;
    }

    final target = await showModalBottomSheet<WhatsAppTarget>(
      context: context,
      backgroundColor: AppColors.scaffoldBg,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Responsive(context).dp(20)),
        ),
      ),
      builder: (sheetContext) => WhatsAppStatusSheet(
        targets: targets,
        onSelected: (target) => Navigator.of(sheetContext).pop(target),
      ),
    );
    if (!mounted || target == null) return;

    setState(() => _busy = true);
    final result = await _export.postPreviewToWhatsApp(
      _previewKey,
      target: target,
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!result.ok) _msg(result.message);
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final font = kStatusFonts[_fontIndex];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Status',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
                child: RepaintBoundary(
                  key: _previewKey,
                  child: StatusPreviewCard(
                    text: _controller.text,
                    textColor: _textColor,
                    colors: _backgrounds[_bgIndex],
                    scale: _scale,
                    fontFamily: font.fontFamily,
                    fontWeight: font.weight,
                    fontStyle: font.style,
                    letterSpacing: font.letterSpacing,
                    onTap: () =>
                        setState(() => _activeTab = StatusEditorTab.text),
                  ),
                ),
              ),
            ),
            SizedBox(height: r.dp(10)),
            StatusEditorPanel(
              controller: _controller,
              activeTab: _activeTab,
              onTabChanged: (t) => setState(() => _activeTab = t),
              fonts: kStatusFonts,
              fontIndex: _fontIndex,
              onFontChanged: (i) => setState(() => _fontIndex = i),
              textColors: kStatusTextColors,
              selectedTextColor: _textColor,
              onTextColorChanged: (c) => setState(() => _textColor = c),
              backgrounds: _backgrounds,
              bgIndex: _bgIndex,
              onBgChanged: (i) => setState(() => _bgIndex = i),
              scale: _scale,
              onScaleChanged: (v) => setState(() => _scale = v),
              onSave: () => _runExport(
                () => _export.savePreview(
                  _previewKey,
                  pixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
              ),
              onShare: () => _runExport(
                () => _export.sharePreview(
                  _previewKey,
                  pixelRatio: MediaQuery.devicePixelRatioOf(context),
                  shareOrigin: _shareOrigin(),
                ),
              ),
              onPost: _postStatus,
            ),
          ],
        ),
      ),
    );
  }
}
