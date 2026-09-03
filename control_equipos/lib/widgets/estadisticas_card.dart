import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

/// Tarjeta de estadísticas de la pantalla de Inicio: 3 cajas
/// (Operativos / Con Falla / Mantenimiento).
class EstadisticasCard extends StatelessWidget {
  final int operativos;
  final int conFalla;
  final int enMantenimiento;

  const EstadisticasCard({
    super.key,
    required this.operativos,
    required this.conFalla,
    required this.enMantenimiento,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _EstadisticaBox(
            valor: operativos,
            etiqueta: 'OPERATIVOS',
            color: AppConstants.verdeOperativo,
            fondo: AppConstants.verdeFondo,
            borde: AppConstants.verdeBorde,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _EstadisticaBox(
            valor: conFalla,
            etiqueta: 'CON FALLA',
            color: AppConstants.rojoFalla,
            fondo: AppConstants.rojoFondo,
            borde: AppConstants.rojoBorde,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _EstadisticaBox(
            valor: enMantenimiento,
            etiqueta: 'MANTENIMIENTO',
            color: AppConstants.ambarMantenimiento,
            fondo: AppConstants.ambarFondo,
            borde: AppConstants.ambarBorde,
          ),
        ),
      ],
    );
  }
}

class _EstadisticaBox extends StatelessWidget {
  final int valor;
  final String etiqueta;
  final Color color;
  final Color fondo;
  final Color borde;

  const _EstadisticaBox({
    required this.valor,
    required this.etiqueta,
    required this.color,
    required this.fondo,
    required this.borde,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borde),
      ),
      child: Column(
        children: [
          Text(
            '$valor',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: color.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}