import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../utils/app_constants.dart';

/// Badge (etiqueta con color) que muestra el estado de un equipo:
/// verde=operativo, rojo=falla, ámbar=mantenimiento.
///
/// [compacto] = true  -> usa el texto corto (OK / MAL / MANT), pensado
///   para listas o filas donde el espacio es limitado.
/// [compacto] = false -> usa el texto largo (OPERATIVO / CON FALLA /
///   MANTENIMIENTO), pensado para el panel de detalle.
class EstadoBadge extends StatelessWidget {
  final EstadoEquipo estado;
  final bool compacto;

  const EstadoBadge({
    super.key,
    required this.estado,
    this.compacto = true,
  });

  @override
  Widget build(BuildContext context) {
    final colores = _coloresPara(estado);
    final texto = compacto ? estado.etiquetaCorta : estado.etiqueta;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compacto ? 8 : 12,
        vertical: compacto ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: colores.fondo,
        borderRadius: BorderRadius.circular(compacto ? 8 : 10),
        border: Border.all(color: colores.borde),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colores.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: compacto ? 11 : 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: colores.color,
            ),
          ),
        ],
      ),
    );
  }

  _EstadoColores _coloresPara(EstadoEquipo estado) {
    switch (estado) {
      case EstadoEquipo.operativo:
        return _EstadoColores(
          color: AppConstants.verdeOperativo,
          fondo: AppConstants.verdeFondo,
          borde: AppConstants.verdeBorde,
        );
      case EstadoEquipo.falla:
        return _EstadoColores(
          color: AppConstants.rojoFalla,
          fondo: AppConstants.rojoFondo,
          borde: AppConstants.rojoBorde,
        );
      case EstadoEquipo.mantenimiento:
        return _EstadoColores(
          color: AppConstants.ambarMantenimiento,
          fondo: AppConstants.ambarFondo,
          borde: AppConstants.ambarBorde,
        );
    }
  }
}

class _EstadoColores {
  final Color color;
  final Color fondo;
  final Color borde;

  const _EstadoColores({
    required this.color,
    required this.fondo,
    required this.borde,
  });
}