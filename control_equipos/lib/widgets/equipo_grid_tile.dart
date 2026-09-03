import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../utils/app_constants.dart';

/// Celda cuadrada de la grilla de Equipos: color según estado, número
/// de PC, y un check verde en la esquina cuando está seleccionada para
/// reporte masivo.
class EquipoGridTile extends StatelessWidget {
  final Equipo equipo;
  final String numero;
  final bool seleccionado;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const EquipoGridTile({
    super.key,
    required this.equipo,
    required this.numero,
    required this.seleccionado,
    required this.onTap,
    this.onLongPress,
  });

  Color get _color {
    switch (equipo.estado) {
      case EstadoEquipo.operativo:
        return AppConstants.verdeOperativo;
      case EstadoEquipo.falla:
        return AppConstants.rojoFalla;
      case EstadoEquipo.mantenimiento:
        return AppConstants.ambarMantenimiento;
    }
  }

  Color get _fondo {
    switch (equipo.estado) {
      case EstadoEquipo.operativo:
        return AppConstants.verdeFondo;
      case EstadoEquipo.falla:
        return AppConstants.rojoFondo;
      case EstadoEquipo.mantenimiento:
        return AppConstants.ambarFondo;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: _fondo,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: seleccionado ? AppConstants.azulPrimario : _color,
              width: seleccionado ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.computer_rounded, color: _color, size: 20),
                    const SizedBox(height: 4),
                    Text(
                      numero,
                      style: TextStyle(
                        color: _color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (seleccionado)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppConstants.azulPrimario,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, size: 12, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}