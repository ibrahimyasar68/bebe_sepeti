import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_strings.dart';
import 'core/constants/app_theme.dart';
import 'domain/entities/analysis_report.dart';
import 'presentation/about/about_screen.dart';
import 'presentation/camera/camera_screen.dart';
import 'presentation/history/history_screen.dart';
import 'presentation/preview/preview_screen.dart';
import 'presentation/profile/allergy_profile_screen.dart';
import 'presentation/result/result_screen.dart';

/// Uygulamanın sayfa yönlendirmelerini tanımlayan router.
/// Açılış ekranı artık native splash ile karşılandığından uygulama
/// doğrudan kamera ekranıyla başlar.
final appRouter = GoRouter(
  initialLocation: '/camera',
  routes: [
    GoRoute(
      path: '/camera',
      builder: (context, state) => const CameraScreen(),
    ),
    GoRoute(
      path: '/preview',
      builder: (context, state) => PreviewScreen(imagePath: state.extra as String),
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) => ResultScreen(report: state.extra as AnalysisReport),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/allergies',
      builder: (context, state) => const AllergyProfileScreen(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => const AboutScreen(),
    ),
  ],
);

/// BebeSepeti uygulamasının kök widget'ı
class BebeSepetiApp extends StatelessWidget {
  const BebeSepetiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
