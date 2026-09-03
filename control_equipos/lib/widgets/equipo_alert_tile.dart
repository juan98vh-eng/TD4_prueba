import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../utils/app_constants.dart';
import 'estado_badge.dart';

/// Fila de la sección "Alertas Activas" del Home: solo se usa con
/// equipos en falla o mantenimiento (nunca operativos).
class EquipoAlertTile extends StatelessWidget {
  final Equipo equipo;
  final VoidCallback onTap;

  const EquipoAlertTile({super.key, required this.equipo, required this.onTap});

  Color get _color {
    switch (equipo.estado) {
      case EstadoEquipo.falla:
        return AppConstants.rojoFalla;
      case EstadoEquipo.mantenimiento:
        return AppConstants.ambarMantenimiento;
      case EstadoEquipo.operativo:
        return AppConstants.verdeOperativo;
    }
  }

  Color get _fondo {
    switch (equipo.estado) {
      case EstadoEquipo.falla:
        return AppConstants.rojoFondo;
      case EstadoEquipo.mantenimiento:
        return AppConstants.ambarFondo;
      case EstadoEquipo.operativo:
        return AppConstants.verdeFondo;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppConstants.alturaTactilMinima),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _fondo,
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: _color, width: 3)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      equipo.codigo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: AppConstants.textoClaro,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (equipo.observacion == null || equipo.observacion!.trim().isEmpty)
                          ? 'Sin descripción'
                          : equipo.observacion!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: AppConstants.textoSecundarioOscuro),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              EstadoBadge(estado: equipo.estado),
            ],
          ),
        ),
      ),
    );
  }
}