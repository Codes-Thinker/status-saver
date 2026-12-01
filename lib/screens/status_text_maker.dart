import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/models/status_template.dart';
import 'package:watsapp_status_sever/screens/create_status_screen.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/status_category_bar.dart';

class TextStatusMakerScreen extends StatefulWidget {
  const TextStatusMakerScreen({super.key});

  @override
  State<TextStatusMakerScreen> createState() => _TextStatusMakerScreenState();
}

class _TextStatusMakerScreenState extends State<TextStatusMakerScreen> {
  StatusCategory _selected = StatusCategory.all;

  List<StatusTemplate> get _list {
    if (_selected == StatusCategory.all) return statusTemplates;
    return statusTemplates.where((t) => t.category == _selected).toList();
  }

  void _openEditor({StatusTemplate? template}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateStatusScreen(initialTemplate: template),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final items = _list;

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
          'Text Status Maker',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
            child: Text(
              'Pick a design, edit the text and post it to your status.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: r.sp(12.5),
              ),
            ),
          ),
          SizedBox(height: r.dp(12)),
          StatusCategoryBar(
            selected: _selected,
            onSelect: (cat) => setState(() => _selected = cat),
          ),
          SizedBox(height: r.dp(14)),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(r.horizontalPadding),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: r.dp(12),
                mainAxisSpacing: r.dp(12),
              ),
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return GestureDetector(
                    onTap: () => _openEditor(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(r.dp(16)),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            color: AppColors.primary,
                            size: r.dp(32),
                          ),
                          SizedBox(height: r.dp(8)),
                          Text(
                            'Create Your Own',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: r.sp(13),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final template = items[index - 1];
                return GestureDetector(
                  onTap: () => _openEditor(template: template),
                  child: Container(
                    padding: EdgeInsets.all(r.dp(12)),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(r.dp(16)),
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
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
