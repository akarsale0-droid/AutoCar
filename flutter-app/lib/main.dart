import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_config.dart';
import 'core/diag/diag_markers.dart';
import 'core/router/app_router.dart';
import 'core/supabase/supabase_init.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  // Diagnostic build: phase markers pinpoint where startup stops if the
  // process dies instantly (shown on-screen by DiagActivity next launch).
  await DiagMarkers.mark('main-entered');
  // ── Startup safety net ────────────────────────────────────────────────
  // ANY error thrown before the first frame (backend init, plugin setup,
  // zone errors) is captured here and shown as a friendly error screen
  // instead of killing the process instantly ("app closes by itself").
  // The app must never vanish without a trace on launch.
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await DiagMarkers.mark('binding-ready');
  final previousErrorWidgetBuilder = ErrorWidget.builder;
  ErrorWidget.builder = (details) {
    final original = previousErrorWidgetBuilder(details);
    if (original is MaterialApp || original.runtimeType.toString().contains('Error')) {
      // Keep framework fallback for unexpected widget errors.
    }
    return _StartupErrorScreen(details: details);
  };
  binding.platformDispatcher.onError = (error, stack) {
    debugPrint('AutoMarket caught startup error: $error\n$stack');
    return true; // handled: do not crash the isolate
  };
  await DiagMarkers.mark('before-backend-init');
  try {
    await initBackend(); // no-op in demo mode (no --dart-define keys)
  } catch (e, s) {
    debugPrint('AutoMarket backend init failed (demo mode continues): $e\n$s');
    // Backend setup must never block the app from opening; fall back to demo mode.
  }
  await DiagMarkers.mark('backend-init-done');
  // Zone guard: any error escaping the widget tree (timers, plugins,
  // navigation) is logged instead of killing the process silently.
  runZonedGuarded(
    () => runApp(const ProviderScope(child: AutoMarketApp())),
    (error, stack) {
      debugPrint('AutoMarket uncaught zone error: $error\n$stack');
    },
  );
  await DiagMarkers.mark('runApp-called');
}

/// Shown only if a widget/framework error escapes during startup.
/// Keeps the user informed instead of an instant silent exit.
class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.details});
  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 56, color: Colors.orange),
                  const SizedBox(height: 16),
                  const Text(
                    'حدث خطأ أثناء فتح التطبيق',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    details.exceptionAsString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'أعد فتح التطبيق، وإذا استمرت المشكلة أرسل لقطة من هذه الشاشة للدعم.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AutoMarketApp extends StatelessWidget {
  const AutoMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConfig.appNameAr,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system, // فاتح / داكن حسب النظام
      routerConfig: appRouter,
      locale: const Locale('ar'), // Arabic RTL default; add 'en' toggle in profile
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
