import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../models/salon.dart';
import '../services/equipo_service.dart';
import '../services/salon_service.dart';
import '../utils/app_constants.dart';

/// Pantalla "Salones" (tab 3): lista de todas las aulas registradas,
/// cada una con su barra de salud y el resumen de fallas/mantenimiento.
class SalonesScreen extends StatelessWidget {
  final Salon salonActual;
  final EquipoService equipoService;

  const SalonesScreen({
    super.key,
    required this.salonActual,
    required this.equipoService,
  });

  @override
  Widget build(BuildContext context) {
    final salonService = SalonService();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aulas registradas',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppConstants.textoSecundarioOscuro,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: FutureBuilder<List<Salon>>(
                  future: salonService.obtenerSalones(),
                  builder: (context, snapshot) {
                    final salones = snapshot.data ?? [salonActual];
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return ListView.separated(
                      itemCount: salones.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == salones.length) {
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppConstants.superficieOscura,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppConstants.bordeOscuro),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline_rounded,
                                    size: 18, color: AppConstants.textoSecundarioOscuro),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Agrega más aulas insertando filas en la tabla "salones" '
                                    'de Supabase.',
                                    style: TextStyle(fontSize: 12, color: AppConstants.textoSecundarioOscuro),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return _SalonTile(salon: salones[index], equipoService: equipoService);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SalonTile extends StatelessWidget {
  final Salon salon;
  final EquipoService equipoService;

  const _SalonTile({required this.salon, required this.equipoService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Equipo>>(
      stream: equipoService.streamEquiposPorSalon(salon.id),
      builder: (context, snapshot) {
        final equipos = snapshot.data ?? const <Equipo>[];
        final operativos = equipos.where((e) => e.estado == EstadoEquipo.operativo).length;
        final conFalla = equipos.where((e) => e.estado == EstadoEquipo.falla).length;
        final enMantenimiento = equipos.where((e) => e.estado == EstadoEquipo.mantenimiento).length;

        final double ratio = equipos.isEmpty ? 0 : operativos / equipos.length;
        final int porcentaje = (ratio * 100).round();
        final Color colorSalud = porcentaje >= 80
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
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppConstants.azulPrimario.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.meeting_room_rounded, color: AppConstants.azulPrimario, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          salon.nombre,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                            color: AppConstants.textoClaro,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${equipos.length} equipos · $conFalla fallas · $enMantenimiento mant.',
                          style: TextStyle(fontSize: 11.5, color: AppConstants.textoSecundarioOscuro),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$porcentaje%',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: colorSalud),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  backgroundColor: AppConstants.bordeOscuro,
                  valueColor: AlwaysStoppedAnimation<Color>(colorSalud),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}