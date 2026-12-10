import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

enum StatusEditorTab {
  text('Text', CupertinoIcons.pencil),
  font('Font', CupertinoIcons.textformat),
  color('Color', CupertinoIcons.paintbrush),
  background('Background', CupertinoIcons.photo),
  size('Size', CupertinoIcons.textformat_size);

  final String label;
  final IconData icon;

  const StatusEditorTab(this.label, this.icon);
}

class StatusFontOption {
  final String name;
  final String sample;
  final FontWeight weight;
  final FontStyle style;
  final double letterSpacing;
  final String? fontFamily;

  const StatusFontOption({
    required this.name,
    required this.sample,
    required this.weight,
    this.style = FontStyle.normal,
    this.letterSpacing = 0.2,
    this.fontFamily,
  });
}

class StatusEditorPanel extends StatelessWidget {
  final TextEditingController controller;
  final StatusEditorTab activeTab;
  final ValueChanged<StatusEditorTab> onTabChanged;
  final List<StatusFontOption> fonts;
  final int fontIndex;
  final ValueChanged<int> onFontChanged;
  final List<Color> textColors;
  final Color selectedTextColor;
  final ValueChanged<Color> onTextColorChanged;
  final List<List<Color>> backgrounds;
  final int bgIndex;
  final ValueChanged<int> onBgChanged;
  final double scale;
  final ValueChanged<double> onScaleChanged;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onPost;

  const StatusEditorPanel({
    super.key,
    required this.controller,
    required this.activeTab,
    required this.onTabChanged,
    required this.fonts,
    required this.fontIndex,
    required this.onFontChanged,
    required this.textColors,
    required this.selectedTextColor,
    required this.onTextColorChanged,
    required this.backgrounds,
    required this.bgIndex,
    required this.onBgChanged,
    required this.scale,
    required this.onScaleChanged,
    required this.onSave,
    required this.onShare,
    required this.onPost,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        r.horizontalPadding,
        r.dp(12),
        r.horizontalPadding,
        r.dp(14),
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(r.dp(20))),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToolBody(r),
          SizedBox(height: r.dp(12)),
          _buildTabs(r),
          SizedBox(height: r.dp(12)),
          _buildActions(r),
        ],
      ),
    );
  }

  Widget _buildToolBody(Responsive r) {
    switch (activeTab) {
      case StatusEditorTab.text:
        return TextField(
          controller: controller,
          maxLines: 2,
          style: TextStyle(color: AppColors.textPrimary, fontSize: r.sp(14)),
          decoration: InputDecoration(
            hintText: 'Write your status text...',
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(r.dp(12)),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(r.dp(12)),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        );

      case StatusEditorTab.font:
        return SizedBox(
          height: r.dp(58),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: fonts.length,
            separatorBuilder: (_, __) => SizedBox(width: r.dp(8)),
            itemBuilder: (_, i) {
              final f = fonts[i];
              final active = i == fontIndex;
              return GestureDetector(
                onTap: () => onFontChanged(i),
                child: Container(
                  width: r.dp(78),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(r.dp(12)),
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        f.sample,
                        style: TextStyle(
                          color: active
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: f.weight,
                          fontStyle: f.style,
                          fontFamily: f.fontFamily,
                        ),
                      ),
                      Text(
                        f.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: r.sp(10.5),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

      case StatusEditorTab.color:
        return SizedBox(
          height: r.dp(42),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: textColors.length,
            separatorBuilder: (_, __) => SizedBox(width: r.dp(10)),
            itemBuilder: (_, i) {
              final c = textColors[i];
              final active = c == selectedTextColor;
              return GestureDetector(
                onTap: () => onTextColorChanged(c),
                child: Container(
                  width: r.dp(36),
                  height: r.dp(36),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.border,
                      width: active ? 2.5 : 1.2,
                    ),
                  ),
                ),
              );
            },
          ),
        );

      case StatusEditorTab.background:
        return SizedBox(
          height: r.dp(44),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: backgrounds.length,
            separatorBuilder: (_, __) => SizedBox(width: r.dp(10)),
            itemBuilder: (_, i) {
              final bg = backgrounds[i];
              final active = i == bgIndex;
              return GestureDetector(
                onTap: () => onBgChanged(i),
                child: Container(
                  width: r.dp(44),
                  height: r.dp(44),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(r.dp(12)),
                    gradient: LinearGradient(colors: bg),
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.border,
                      width: active ? 2.5 : 1,
                    ),
                  ),
                ),
              );
            },
          ),
        );

      case StatusEditorTab.size:
        return Row(
          children: [
            Text(
              'A',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: r.sp(12),
                fontWeight: FontWeight.w600,
              ),
            ),
            Expanded(
              child: Slider(
                value: scale,
                min: 0.7,
                max: 1.4,
                activeColor: AppColors.primary,
                onChanged: onScaleChanged,
              ),
            ),
            Text(
              'A',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: r.sp(18),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: r.dp(8)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.dp(8),
                vertical: r.dp(4),
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(r.dp(8)),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '${(scale * 100).round()}%',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: r.sp(11.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildTabs(Responsive r) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: StatusEditorTab.values.map((tab) {
        final active = tab == activeTab;
        return GestureDetector(
          onTap: () => onTabChanged(tab),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                tab.icon,
                size: r.dp(20),
                color: active ? AppColors.primary : AppColors.textSecondary,
              ),
              SizedBox(height: r.dp(3)),
              Text(
                tab.label,
                style: TextStyle(
                  color: active ? AppColors.primary : AppColors.textSecondary,
                  fontSize: r.sp(11),
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActions(Responsive r) {
    return Row(
      children: [
        _SmallBtn(icon: CupertinoIcons.arrow_down_to_line, onTap: onSave),
        SizedBox(width: r.dp(8)),
        _SmallBtn(icon: CupertinoIcons.share, onTap: onShare),
        SizedBox(width: r.dp(10)),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onPost,
            icon: Icon(CupertinoIcons.paperplane, size: r.dp(18)),
            label: const Text('Post to Status'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: r.dp(12)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(r.dp(12)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SmallBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.dp(44),
        height: r.dp(44),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(r.dp(12)),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: r.dp(20)),
      ),
    );
  }
}
