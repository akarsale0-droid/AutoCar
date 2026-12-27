import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Initializes Supabase when configured via --dart-define.
/// Without keys the app runs in demo mode (mock data) so the UI is testable.
///
/// Key handling: new Supabase projects issue `sb_publishable_*` keys.
/// supabase_flutter 2.18 accepts them via `publishableKey:` (the legacy
/// `anonKey:` parameter is deprecated). We pass the provided key as
/// publishableKey; if a future SDK rejects a legacy JWT anon key there,
/// the initialize call throws and main() falls back to demo mode instead
/// of crashing — the app always opens.
Future<Supabase?> initBackend() async {
  if (!AppConfig.hasSupabase) return null;
  return Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );
}

SupabaseClient? get supabaseClient =>
    AppConfig.hasSupabase ? Supabase.instance.client : null;
