/// Los 3 estados posibles de un equipo. Coincide con el CHECK constraint
/// de la columna `estado` en la base de datos (ver migration_estados.sql).
enum EstadoEquipo { operativo, falla, mantenimiento }

extension EstadoEquipoX on EstadoEquipo {
  static EstadoEquipo fromDb(String value) {
    switch (value) {
      case 'falla':
        return EstadoEquipo.falla;
      case 'mantenimiento':
        return EstadoEquipo.mantenimiento;
      case 'operativo':
      default:
        return EstadoEquipo.operativo;
    }
  }

  String toDb() {
    switch (this) {
      case EstadoEquipo.falla:
        return 'falla';
      case EstadoEquipo.mantenimiento:
        return 'mantenimiento';
      case EstadoEquipo.operativo:
        return 'operativo';
    }
  }

  /// Texto largo para formularios/detalle: OPERATIVO / CON FALLA / MANTENIMIENTO
  String get etiqueta {
    switch (this) {
      case EstadoEquipo.operativo:
        return 'OPERATIVO';
      case EstadoEquipo.falla:
        return 'CON FALLA';
      case EstadoEquipo.mantenimiento:
        return 'MANTENIMIENTO';
    }
  }

  /// Texto corto para badges: OK / MAL / MANT
  String get etiquetaCorta {
    switch (this) {
      case EstadoEquipo.operativo:
        return 'OK';
      case EstadoEquipo.falla:
        return 'MAL';
      case EstadoEquipo.mantenimiento:
        return 'MANT';
    }
  }

  bool get esAlerta => this != EstadoEquipo.operativo;
}

/// Modelo que representa un computador (PC) del salón.
///
/// Coincide con la tabla `equipos` después de la migración:
/// ```sql
/// estado TEXT NOT NULL DEFAULT 'operativo'
///   CHECK (estado IN ('operativo','falla','mantenimiento')),
/// updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
/// ```
class Equipo {
  final String id;
  final String codigo;
  final EstadoEquipo estado;
  final String? observacion;
  final String salonId;
  final DateTime? updatedAt;

  const Equipo({
    required this.id,
    required this.codigo,
    required this.estado,
    required this.salonId,
    this.observacion,
    this.updatedAt,
  });

  factory Equipo.fromJson(Map<String, dynamic> json) {
    return Equipo(
      id: json['id'] as String,
      codigo: json['codigo'] as String,
      estado: EstadoEquipoX.fromDb(json['estado'] as String),
      observacion: json['observacion'] as String?,
      salonId: json['salon_id'] as String,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigo': codigo,
      'estado': estado.toDb(),
      'observacion': observacion,
      'salon_id': salonId,
    };
  }

  @override
  bool operator ==(Object other) => other is Equipo && other.id == id;

  @override
  int get hashCode => id.hashCode;
}