import '../config/supabase_config.dart';
import '../models/salon.dart';

/// Capa de acceso a datos para la tabla `salones`.
class SalonService {
  final _client = SupabaseConfig.client;

  /// Lista todos los salones registrados, ordenados por nombre.
  Future<List<Salon>> obtenerSalones() async {
    final data = await _client.from('salones').select().order('nombre');
    return (data as List)
        .map((row) => Salon.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Obtiene (o crea si no existe) el salón por nombre. Útil para
  /// garantizar que la app siempre tenga al menos el "Salón 317" con el
  /// que trabajar, tal como lo insertó el script SQL inicial.
  Future<Salon> obtenerOCrearSalon(String nombre) async {
    final existentes = await _client
        .from('salones')
        .select()
        .eq('nombre', nombre)
        .limit(1);

    if ((existentes as List).isNotEmpty) {
      return Salon.fromJson(existentes.first as Map<String, dynamic>);
    }

    final creado = await _client
        .from('salones')
        .insert({'nombre': nombre})
        .select()
        .single();

    return Salon.fromJson(creado);
  }
}