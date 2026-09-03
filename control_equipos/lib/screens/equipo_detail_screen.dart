import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/equipo.dart';
import '../models/salon.dart';
import '../services/equipo_service.dart';
import '../utils/app_constants.dart';
import '../widgets/estado_badge.dart';
import 'equipo_form_screen.dart';

/// Abre el panel de detalle de un equipo como un modal deslizante desde
/// abajo (bottom sheet), igual que en el mockup: se usa al tocar una
/// fila de "Alertas Activas" en el Home.
Future<void> mostrarDetalleEquipo(
  BuildContext context, {
  required Equipo equipo,
  required Salon salon,
  required EquipoService equipoService,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => EquipoDetailSheet(
      equipo: equipo,
      salon: salon,
      equipoService: equipoService,
    ),
  );
}

/// Contenido del panel de detalle: código, badge de estado, descripción
/// de la última novedad, fecha del reporte y botón "Actualizar Estado".
class EquipoDetailSheet extends StatelessWidget {
  final Equipo equipo;
  final Salon salon;
  final EquipoService equipoService;

  const EquipoDetailSheet({
    super.key,
    required this.equipo,
    required this.salon,
    required this.equipoService,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppConstants.superficieOscura,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppConstants.bordeOscuro),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppConstants.bordeOscuro,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppConstants.azulPrimario.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.computer_rounded, color: AppConstants.azulPrimario),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    equipo.codigo,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppConstants.textoClaro,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            EstadoBadge(estado: equipo.estado, compacto: false),
            const SizedBox(height: 20),
            Text(
              'DESCRIPCIÓN',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppConstants.textoSecundarioOscuro,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppConstants.superficieOscuraAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppConstants.bordeOscuro),
              ),
              child: Text(
                (equipo.observacion == null || equipo.observacion!.trim().isEmpty)
                    ? 'Sin novedades registradas.'
                    : equipo.observacion!.trim(),
                style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppConstants.textoClaro),
              ),
            ),
            if (equipo.updatedAt != null) ...[
              const SizedBox(height: 10),
              Text(
                'Reportado ${DateFormat('dd/MM HH:mm').format(equipo.updatedAt!.toLocal())}',
                style: TextStyle(fontSize: 11.5, color: AppConstants.textoSecundarioOscuro),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('Actualizar Estado'),
                onPressed: () {
                  Navigator.of(context).pop();
                  ReporteDialog.mostrar(
                    context,
                    equipos: [equipo],
                    equipoService: equipoService,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}