import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_template.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class StatusTemplateCard extends StatelessWidget {
  final StatusTemplate template;
  final VoidCallback onTap;

  const StatusTemplateCard({
    super.key,
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(r.dp(14)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r.dp(18)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: template.colors,
          ),
        ),
        child: Text(
          template.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: r.sp(17),
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
    );
  }
}
