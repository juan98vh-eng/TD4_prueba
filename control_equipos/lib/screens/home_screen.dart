import 'dart:async';
import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../models/salon.dart';
import '../services/equipo_service.dart';
import '../utils/app_constants.dart';
import '../widgets/equipo_alert_tile.dart';
import '../widgets/estadisticas_card.dart';
import '../widgets/salud_bar.dart';
import 'equipo_detail_screen.dart';
import 'equipo_form_screen.dart';

/// Pantalla "Inicio" (tab 1): estado general del salón, salud, alertas
/// activas y accesos rápidos a reportar (individual o masivo).
class HomeScreen extends StatefulWidget {
  final Salon salon;
  final EquipoService equipoService;

  /// Cambia a la pestaña "Equipos" (usado por los botones de reporte).
  final VoidCallback onIrAEquipos;

  const HomeScreen({
    super.key,
    required this.salon,
    required this.equipoService,
    required this.onIrAEquipos,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _primeraCarga = true;
  bool _mostrarToast = false;
  Timer? _timer;
  Stream<List<Equipo>>? _equiposStream;

  @override
  void initState() {
    super.initState();
    _equiposStream = widget.equipoService.streamEquiposPorSalon(widget.salon.id);
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Solo recreamos el stream si cambió el salón mostrado, no en cada rebuild.
    if (oldWidget.salon.id != widget.salon.id) {
      _equiposStream = widget.equipoService.streamEquiposPorSalon(widget.salon.id);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _notificarActualizacion() {
    if (_primeraCarga) {
      _primeraCarga = false;
      return;
    }
    if (!mounted) return;
    setState(() => _mostrarToast = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _mostrarToast = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Equipo>>(
        stream: _equiposStream ??= widget.equipoService.streamEquiposPorSalon(widget.salon.id),
        builder: (context, snapshot) {
          final equipos = snapshot.data ?? const <Equipo>[];
          final cargando = snapshot.connectionState == ConnectionState.waiting;

          if (snapshot.hasData) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _notificarActualizacion());
          }

          final operativos = equipos.where((e) => e.estado == EstadoEquipo.operativo).length;
          final conFalla = equipos.where((e) => e.estado == EstadoEquipo.falla).length;
          final enMantenimiento = equipos.where((e) => e.estado == EstadoEquipo.mantenimiento).length;
          final alertas = equipos.where((e) => e.estado.esAlerta).toList()
            ..sort((a, b) => a.codigo.compareTo(b.codigo));

          return Stack(
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.computer_rounded, size: 16, color: AppConstants.azulPrimario),
                                    const SizedBox(width: 6),
                                    Text(
                                      'CONTROL DE EQUIPOS',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        color: AppConstants.textoSecundarioOscuro,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.salon.nombre,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppConstants.textoClaro,
                                  ),
                                ),
                                Text(
                                  '${equipos.length} equipos registrados',
                                  style: TextStyle(fontSize: 12.5, color: AppConstants.textoSecundarioOscuro),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      cargando
                          ? const _EstadisticasSkeleton()
                          : EstadisticasCard(
                              operativos: operativos,
                              conFalla: conFalla,
                              enMantenimiento: enMantenimiento,
                            ),
                      const SizedBox(height: 14),
                      SaludBar(operativos: operativos, total: equipos.length),
                      const SizedBox(height: 24),

                      Text(
                        'ALERTAS ACTIVAS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: AppConstants.textoSecundarioOscuro,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (alertas.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppConstants.superficieOscura,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppConstants.bordeOscuro),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline_rounded,
                                  color: AppConstants.verdeOperativo, size: 18),
                              const SizedBox(width: 10),
                              Text(
                                'Sin alertas activas por el momento.',
                                style: TextStyle(fontSize: 12.5, color: AppConstants.textoSecundarioOscuro),
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: alertas
                              .map(
                                (e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: EquipoAlertTile(
                                    equipo: e,
                                    onTap: () => mostrarDetalleEquipo(
                                      context,
                                      equipo: e,
                                      salon: widget.salon,
                                      equipoService: widget.equipoService,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text('+ Nuevo Reporte'),
                          onPressed: widget.onIrAEquipos,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.fact_check_outlined, size: 18),
                              label: const Text('Reporte Masivo'),
                              onPressed: widget.onIrAEquipos,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                              label: const Text('Escanear QR'),
                              onPressed: () => _mostrarProximamenteQR(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ---- Toast "Actualizando..." ----
              Positioned(
                left: 16,
                bottom: 16,
                child: AnimatedOpacity(
                  opacity: _mostrarToast ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppConstants.superficieOscuraAlt,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppConstants.bordeOscuro),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_rounded, size: 16, color: AppConstants.verdeOperativo),
                          const SizedBox(width: 8),
                          Text(
                            'Actualizando...',
                            style: TextStyle(fontSize: 12.5, color: AppConstants.textoClaro),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _mostrarProximamenteQR(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppConstants.superficieOscura,
        title: const Text('Escanear QR', style: TextStyle(color: AppConstants.textoClaro)),
        content: Text(
          'Aquí se integraría un paquete como mobile_scanner para leer el '
          'código QR pegado en cada PC y abrir directamente su reporte. '
          'Queda como siguiente iteración del proyecto.',
          style: TextStyle(color: AppConstants.textoSecundarioOscuro),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}

class _EstadisticasSkeleton extends StatelessWidget {
  const _EstadisticasSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i == 2 ? 0 : 10),
            height: 80,
            decoration: BoxDecoration(
              color: AppConstants.superficieOscura,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      }),
    );
  }
}