import '../config/supabase_config.dart';
import '../models/equipo.dart';

/// Capa de acceso a datos para la tabla `equipos`.
class EquipoService {
  final _client = SupabaseConfig.client;

  /// Flujo reactivo de todos los equipos de un salón, ordenados por código.
  Stream<List<Equipo>> streamEquiposPorSalon(String salonId) {
    return _client
        .from('equipos')
        .stream(primaryKey: ['id'])
        .eq('salon_id', salonId)
        .order('codigo', ascending: true)
        .map((rows) => rows.map(Equipo.fromJson).toList());
  }

  /// Consulta puntual (no reactiva) de los equipos de un salón.
  Future<List<Equipo>> obtenerEquiposPorSalon(String salonId) async {
    final data = await _client
        .from('equipos')
        .select()
        .eq('salon_id', salonId)
        .order('codigo', ascending: true);
    return (data as List)
        .map((row) => Equipo.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Actualiza el estado y la observación de UN equipo.
  /// Es la operación del botón "Guardar Reporte" / "Actualizar Estado".
  Future<void> actualizarEstado({
    required String equipoId,
    required EstadoEquipo estado,
    String? observacion,
  }) async {
    await _client.from('equipos').update({
      'estado': estado.toDb(),
      'observacion': (observacion == null || observacion.trim().isEmpty) ? null : observacion.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', equipoId);
  }

  /// Reporte masivo: aplica el mismo estado/observación a varios equipos
  /// a la vez. Usado por el flujo "Reporte Masivo" desde la grilla de
  /// Equipos (selección múltiple).
  Future<void> actualizarEstadoMasivo({
    required List<String> equipoIds,
    required EstadoEquipo estado,
    String? observacion,
  }) async {
    if (equipoIds.isEmpty) return;
    await _client.from('equipos').update({
      'estado': estado.toDb(),
      'observacion': (observacion == null || observacion.trim().isEmpty) ? null : observacion.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).inFilter('id', equipoIds);
  }

  /// Registra un nuevo equipo dentro de un salón.
  Future<void> crearEquipo({
    required String codigo,
    required String salonId,
  }) async {
    await _client.from('equipos').insert({
      'codigo': codigo,
      'estado': EstadoEquipo.operativo.toDb(),
      'salon_id': salonId,
    });
  }

  /// Elimina un equipo (uso administrativo, opcional).
  Future<void> eliminarEquipo(String equipoId) async {
    await _client.from('equipos').delete().eq('id', equipoId);
  }
}