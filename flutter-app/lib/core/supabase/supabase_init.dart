import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Initializes Supabase + Firebase when configured via --dart-define.
/// Without keys the app runs in demo mode (mock data) so the UI is testable.
Future<Supabase?> initBackend() async {
  if (!AppConfig.hasSupabase) return null;
  return Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
}

SupabaseClient? get supabaseClient =>
    AppConfig.hasSupabase ? Supabase.instance.client : null;
