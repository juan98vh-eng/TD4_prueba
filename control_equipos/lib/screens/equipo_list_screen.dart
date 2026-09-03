import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../models/salon.dart';
import '../services/equipo_service.dart';
import '../utils/app_constants.dart';
import '../widgets/equipo_grid_tile.dart';
import 'equipo_detail_screen.dart';
import 'equipo_form_screen.dart';

/// Pantalla "Equipos" (tab 2): grilla de los 30 PCs del salón con
/// selección múltiple siempre disponible (patrón "Reporte Masivo").
///
/// - Toque simple sobre un PC: lo selecciona/deselecciona.
/// - Toque largo sobre un PC: abre su detalle individual.
/// - "Reportar →" abre el mismo diálogo de reporte para 1 o varios PCs.
class EquipoListScreen extends StatefulWidget {
  final Salon salon;
  final EquipoService equipoService;

  const EquipoListScreen({
    super.key,
    required this.salon,
    required this.equipoService,
  });

  @override
  State<EquipoListScreen> createState() => _EquipoListScreenState();
}

class _EquipoListScreenState extends State<EquipoListScreen> {
  final Set<String> _seleccionados = {};

  void _toggleSeleccion(String id) {
    setState(() {
      if (_seleccionados.contains(id)) {
        _seleccionados.remove(id);
      } else {
        _seleccionados.add(id);
      }
    });
  }

  Future<void> _reportarSeleccionados(List<Equipo> equipos) async {
    final elegidos = equipos.where((e) => _seleccionados.contains(e.id)).toList();
    if (elegidos.isEmpty) return;

    final guardado = await ReporteDialog.mostrar(
      context,
      equipos: elegidos,
      equipoService: widget.equipoService,
    );

    if (guardado == true && mounted) {
      setState(() => _seleccionados.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Equipo>>(
          stream: widget.equipoService.streamEquiposPorSalon(widget.salon.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error al cargar equipos: ${snapshot.error}'));
            }

            final equipos = snapshot.data ?? const <Equipo>[];

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.salon.nombre,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppConstants.textoClaro,
                        ),
                      ),
                      Text(
                        '${equipos.length} equipos registrados',
                        style: TextStyle(fontSize: 12.5, color: AppConstants.textoSecundarioOscuro),
                      ),
                      const SizedBox(height: 14),

                      // ---- Barra de selección (siempre visible) ----
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_seleccionados.length} seleccionados',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppConstants.textoClaro,
                              ),
                            ),
                          ),
                          if (_seleccionados.isNotEmpty) ...[
                            TextButton(
                              onPressed: () => setState(() => _seleccionados.clear()),
                              child: const Text('Cancelar'),
                            ),
                            const SizedBox(width: 6),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppConstants.azulPrimario,
                                minimumSize: const Size(0, 38),
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                              label: const Text('Reportar'),
                              onPressed: () => _reportarSeleccionados(equipos),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ---- Leyenda de colores ----
                      Row(
                        children: const [
                          _Leyenda(color: AppConstants.verdeOperativo, texto: 'Operativo'),
                          SizedBox(width: 14),
                          _Leyenda(color: AppConstants.rojoFalla, texto: 'Con falla'),
                          SizedBox(width: 14),
                          _Leyenda(color: AppConstants.ambarMantenimiento, texto: 'Mantenimiento'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                          icon: const Icon(Icons.dashboard_customize_outlined, size: 16),
                          label: const Text('TABLERO / DOCENTE'),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Vista de tablero para docente: próximamente.')),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                Expanded(
                  child: equipos.isEmpty
                      ? const Center(child: Text('Aún no hay equipos registrados en este salón.'))
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1,
                          ),
                          itemCount: equipos.length,
                          itemBuilder: (context, index) {
                            final equipo = equipos[index];
                            final numero = equipo.codigo.split('-').last;
                            return EquipoGridTile(
                              equipo: equipo,
                              numero: numero,
                              seleccionado: _seleccionados.contains(equipo.id),
                              onTap: () => _toggleSeleccion(equipo.id),
                              onLongPress: () => mostrarDetalleEquipo(
                                context,
                                equipo: equipo,
                                salon: widget.salon,
                                equipoService: widget.equipoService,
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  final Color color;
  final String texto;
  const _Leyenda({required this.color, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(texto, style: TextStyle(fontSize: 11, color: AppConstants.textoSecundarioOscuro)),
      ],
    );
  }
}