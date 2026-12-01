import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/screens/navigation_bar.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _animate = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _animate = true);
    });

    Future.delayed(const Duration(milliseconds: 2100), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const MainNavigationScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.scaffoldBg,
              AppColors.surfaceCard,
              AppColors.scaffoldBg,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              AnimatedOpacity(
                opacity: _animate ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                child: AnimatedScale(
                  scale: _animate ? 1.0 : 0.85,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack,
                  child: AnimatedSlide(
                    offset: _animate ? Offset.zero : const Offset(0, 0.12),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    child: Column(
                      children: [
                        Container(
                          width: r.dp(92),
                          height: r.dp(92),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(r.dp(28)),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.primary, AppColors.waGreen],
                            ),
                          ),
                          child: Icon(
                            Icons.bolt_rounded,
                            color: Colors.white,
                            size: r.dp(46),
                          ),
                        ),
                        SizedBox(height: r.dp(18)),
                        Text(
                          'Status Saver',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: r.sp(28),
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        SizedBox(height: r.dp(6)),
                        Text(
                          'Save • Organize • Create',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: r.sp(13),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: r.dp(120),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                    minHeight: 3.5,
                    backgroundColor: AppColors.surfaceLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
              ),
              SizedBox(height: r.dp(24)),
            ],
          ),
        ),
      ),
    );
  }
}
