import 'package:flutter/material.dart';
import 'core/themes/app_theme.dart';
import 'routing/app_router.dart';

class DisciplineFlowApp extends StatelessWidget {
  const DisciplineFlowApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DisciplineFlow',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
