import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/services/whatsapp_target_service.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class WhatsAppStatusSheet extends StatelessWidget {
  final List<WhatsAppTarget> targets;
  final ValueChanged<WhatsAppTarget> onSelected;

  const WhatsAppStatusSheet({
    super.key,
    required this.targets,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        r.horizontalPadding,
        r.dp(12),
        r.horizontalPadding,
        r.dp(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Share to Status',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
              ),
            ],
          ),
          SizedBox(height: r.dp(8)),
          if (targets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'WhatsApp is not installed on this device.',
                style: TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            )
          else
            Row(
              children: [
                for (var index = 0; index < targets.length; index++) ...[
                  if (index > 0) SizedBox(width: r.dp(12)),
                  Expanded(
                    child: WhatsAppTargetCard(
                      target: targets[index],
                      onTap: () => onSelected(targets[index]),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class WhatsAppTargetCard extends StatelessWidget {
  final WhatsAppTarget target;
  final VoidCallback onTap;

  const WhatsAppTargetCard({
    super.key,
    required this.target,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final title = target.type == WhatsAppTargetType.business
        ? 'WhatsApp Business'
        : target.name;

    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(r.dp(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r.dp(16)),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: r.dp(20)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r.dp(16)),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _WhatsAppAppIcon(type: target.type, size: r.dp(38)),
              SizedBox(height: r.dp(8)),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: r.sp(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhatsAppAppIcon extends StatelessWidget {
  final WhatsAppTargetType type;
  final double size;

  const _WhatsAppAppIcon({required this.type, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF25D366),
        shape: BoxShape.circle,
      ),
      child: type == WhatsAppTargetType.personal
          ? Icon(Icons.phone_rounded, color: Colors.white, size: size * 0.56)
          : Text(
              'B',
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.58,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
