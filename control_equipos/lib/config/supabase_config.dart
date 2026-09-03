import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuración central de Supabase (BaaS).
///
/// ⚠️ IMPORTANTE:
/// Reemplaza [supabaseUrl] y [supabaseAnonKey] con los valores reales de tu
/// proyecto en https://app.supabase.com → Project Settings → API.
///
/// Por seguridad, en un proyecto real estos valores NO deberían quedar
/// escritos en el código fuente (usa --dart-define o un archivo .env
/// ignorado por git). Para efectos de la guía de aprendizaje se dejan aquí
/// de forma explícita para facilitar el trabajo del aprendiz.
class SupabaseConfig {
  SupabaseConfig._();
static const String supabaseUrl = 'https://hkgmrkjrlbmdygtmlgvb.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_y9_K-bY8XVhDXjwVFWcE7g_sLtf2xDB';

  /// Inicializa el cliente de Supabase. Debe llamarse una sola vez,
  /// antes de runApp(), típicamente en main().
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  /// Acceso rápido al cliente de Supabase desde cualquier parte de la app.
  static SupabaseClient get client => Supabase.instance.client;
}