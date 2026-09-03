import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

/// Barra de progreso "Salud del salón": % de equipos operativos
/// sobre el total. Verde si >=80%, ámbar si >=50%, rojo si menos.
class SaludBar extends StatelessWidget {
  final int operativos;
  final int total;

  const SaludBar({super.key, required this.operativos, required this.total});

  @override
  Widget build(BuildContext context) {
    final double ratio = total == 0 ? 0 : (operativos / total).clamp(0, 1).toDouble();
    final int porcentaje = (ratio * 100).round();

    final Color color = porcentaje >= 80
        ? AppConstants.verdeOperativo
        : porcentaje >= 50
            ? AppConstants.ambarMantenimiento
            : AppConstants.rojoFalla;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.superficieOscura,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppConstants.bordeOscuro),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Salud del salón',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textoSecundarioOscuro,
                ),
              ),
              Text(
                '$porcentaje%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppConstants.bordeOscuro,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}