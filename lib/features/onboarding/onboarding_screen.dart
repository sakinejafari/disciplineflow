import 'package:flutter/material.dart';
import '../../core/themes/app_colors.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.rocket_launch,
      'title': 'Welcome to DisciplineFlow',
      'desc':
          'Master your focus and boost productivity with a smart dashboard.',
      'color': AppColors.primary,
    },
    {
      'icon': Icons.calendar_month,
      'title': 'Plan & Organize',
      'desc':
          'Use weekly and monthly planners to structure your days and weeks.',
      'color': AppColors.purple,
    },
    {
      'icon': Icons.checklist,
      'title': 'Stay on Track',
      'desc':
          'Manage your to-dos, build habits, and track your progress easily.',
      'color': AppColors.success,
    },
    {
      'icon': Icons.trending_up,
      'title': 'See Your Growth',
      'desc': 'Visualize your achievements and stay motivated every day.',
      'color': AppColors.accentColor,
    },
  ];

  void _next() {
    if (_page < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _skip() => _finish();

  void _finish() {
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // ========== light background ==========
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _pages.length,
                itemBuilder: (context, i) {
                  final p = _pages[i];
                  final color = p['color'] as Color;

                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      // ==========Card with shadow and light gradient ==========
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withOpacity(0.12),
                            color.withOpacity(0.04),
                            Colors.white.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          // ========== Soft shadow ==========
                          BoxShadow(
                            color: color.withOpacity(0.15),
                            blurRadius: 40,
                            offset: const Offset(0, 12),
                            spreadRadius: -4,
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: color.withOpacity(0.08),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // ==========Icon with gradient and shadow ==========
                          Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [color, color.withOpacity(0.5)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withOpacity(0.3),
                                  blurRadius: 35,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Icon(
                              p['icon'],
                              size: 64,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 40),

                          // ==========title ==========
                          Text(
                            p['title'],
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color:
                                  isDark ? Colors.white : AppColors.textPrimary,
                              letterSpacing: 0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 16),

                          // ========== Description ==========
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              p['desc'],
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark
                                    ? Colors.white70
                                    : AppColors.textSecondary,
                                height: 1.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ========== Bottom buttons ==========
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ========== Skip ==========
                  TextButton(
                    onPressed: _skip,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: isDark ? Colors.white54 : AppColors.textTertiary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // ========== Indicator ==========
                  Row(
                    children: List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _page == i ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                gradient:
                                    _page == i ? AppColors.gradientBlue : null,
                                color: _page == i
                                    ? null
                                    : isDark
                                        ? Colors.white24
                                        : AppColors.divider,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            )),
                  ),

                  // ========== Next / Get Started ==========
                  ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 6,
                      shadowColor: AppColors.primary.withOpacity(0.3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _page == _pages.length - 1 ? 'Get Started' : 'Next',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
