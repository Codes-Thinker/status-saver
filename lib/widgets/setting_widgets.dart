import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class SettingsGroupLabel extends StatelessWidget {
  final String title;

  const SettingsGroupLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Padding(
      padding: EdgeInsets.only(left: r.dp(4), top: r.dp(8), bottom: r.dp(8)),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: r.sp(11),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _FloatingTileShell extends StatelessWidget {
  final Color accentColor;
  final VoidCallback? onTap;
  final Widget child;

  const _FloatingTileShell({
    required this.accentColor,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(r.dp(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r.dp(18)),
        splashColor: accentColor.withValues(alpha: 0.10),
        highlightColor: accentColor.withValues(alpha: 0.05),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: r.dp(14),
            vertical: r.dp(13),
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(r.dp(18)),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: r.dp(8),
                offset: Offset(0, r.dp(3)),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _TileLeadingBadge extends StatelessWidget {
  final IconData icon;
  final Color accentColor;

  const _TileLeadingBadge({required this.icon, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Container(
      width: r.dp(44),
      height: r.dp(44),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(r.dp(14)),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Icon(icon, color: accentColor, size: r.dp(22)),
    );
  }
}

class SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.value,
    this.enabled = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return _FloatingTileShell(
      accentColor: accentColor,
      onTap: enabled ? () => onChanged(!value) : null,
      child: Row(
        children: [
          _TileLeadingBadge(icon: icon, accentColor: accentColor),
          SizedBox(width: r.dp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(14.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.dp(3)),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: r.dp(8)),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeThumbColor: Colors.white,
            activeTrackColor: accentColor,
            inactiveThumbColor: AppColors.textSecondary,
            inactiveTrackColor: AppColors.surfaceLight,
          ),
        ],
      ),
    );
  }
}

class SettingsNavTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String? badgeText;
  final Color? subtitleColor;
  final VoidCallback onTap;

  const SettingsNavTile({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    this.badgeText,
    this.subtitleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return _FloatingTileShell(
      accentColor: accentColor,
      onTap: onTap,
      child: Row(
        children: [
          _TileLeadingBadge(icon: icon, accentColor: accentColor),
          SizedBox(width: r.dp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: r.sp(14.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (badgeText != null) ...[
                      SizedBox(width: r.dp(8)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: r.dp(7),
                          vertical: r.dp(2),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(r.dp(8)),
                        ),
                        child: Text(
                          badgeText!,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: r.sp(10),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: r.dp(3)),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: subtitleColor ?? AppColors.textSecondary,
                    fontSize: r.sp(12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: r.dp(8)),
          Container(
            width: r.dp(30),
            height: r.dp(30),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(r.dp(10)),
            ),
            child: Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textSecondary,
              size: r.dp(13),
            ),
          ),
        ],
      ),
    );
  }
}
