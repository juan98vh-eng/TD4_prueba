import 'package:flutter/material.dart';
import '../models/equipo.dart';
import '../services/equipo_service.dart';
import '../utils/app_constants.dart';

/// Diálogo "Nuevo Reporte" / "Reporte Masivo".
///
/// Se usa exactamente igual para:
///  - Reportar un solo equipo (desde el detalle de una alerta).
///  - Reportar varios equipos a la vez (desde la selección múltiple en
///    la grilla de Equipos).
///
/// Aplica el patrón **Formulario Táctil**: botones grandes (>=44px),
/// selector de 3 estados en vez de un switch pequeño.
class ReporteDialog extends StatefulWidget {
  final List<Equipo> equipos;
  final EquipoService equipoService;

  const ReporteDialog({
    super.key,
    required this.equipos,
    required this.equipoService,
  });

  /// Muestra el diálogo. Devuelve `true` si se guardó un reporte,
  /// `false`/`null` si se canceló. Útil para que quien lo llama (por
  /// ejemplo la grilla) sepa si debe limpiar la selección.
  static Future<bool?> mostrar(
    BuildContext context, {
    required List<Equipo> equipos,
    required EquipoService equipoService,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => ReporteDialog(equipos: equipos, equipoService: equipoService),
    );
  }

  @override
  State<ReporteDialog> createState() => _ReporteDialogState();
}

class _ReporteDialogState extends State<ReporteDialog> {
  final _observacionController = TextEditingController();
  EstadoEquipo? _estadoSeleccionado;
  bool _guardando = false;

  bool get _esMasivo => widget.equipos.length > 1;

  @override
  void initState() {
    super.initState();
    if (!_esMasivo) {
      _estadoSeleccionado = widget.equipos.first.estado;
      _observacionController.text = widget.equipos.first.observacion ?? '';
    }
  }

  @override
  void dispose() {
    _observacionController.dispose();
    super.dispose();
  }

  bool get _puedeGuardar => _estadoSeleccionado != null && !_guardando;

  Future<void> _guardar() async {
    if (!_puedeGuardar) return;

    final requiereDescripcion = _estadoSeleccionado != EstadoEquipo.operativo;
    if (requiereDescripcion && _observacionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Describe la novedad antes de guardar.')),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      final observacion =
          _observacionController.text.trim().isEmpty ? null : _observacionController.text.trim();

      if (_esMasivo) {
        await widget.equipoService.actualizarEstadoMasivo(
          equipoIds: widget.equipos.map((e) => e.id).toList(),
          estado: _estadoSeleccionado!,
          observacion: observacion,
        );
      } else {
        await widget.equipoService.actualizarEstado(
          equipoId: widget.equipos.first.id,
          estado: _estadoSeleccionado!,
          observacion: observacion,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte guardado correctamente.')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de red al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtitulo =
        _esMasivo ? '${widget.equipos.length} equipos seleccionados' : widget.equipos.first.codigo;

    return Dialog(
      backgroundColor: AppConstants.superficieOscura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppConstants.azulPrimario.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.description_outlined, size: 18, color: AppConstants.azulPrimario),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _esMasivo ? 'Reporte Masivo' : 'Nuevo Reporte',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppConstants.textoClaro,
                          ),
                        ),
                        Text(
                          subtitulo,
                          style: TextStyle(fontSize: 12, color: AppConstants.textoSecundarioOscuro),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'ESTADO A REPORTAR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppConstants.textoSecundarioOscuro,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _EstadoOpcion(
                      texto: 'Con Falla',
                      color: AppConstants.rojoFalla,
                      seleccionado: _estadoSeleccionado == EstadoEquipo.falla,
                      onTap: () => setState(() => _estadoSeleccionado = EstadoEquipo.falla),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _EstadoOpcion(
                      texto: 'Mantenimiento',
                      color: AppConstants.ambarMantenimiento,
                      seleccionado: _estadoSeleccionado == EstadoEquipo.mantenimiento,
                      onTap: () => setState(() => _estadoSeleccionado = EstadoEquipo.mantenimiento),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _EstadoOpcion(
                      texto: 'Operativo',
                      color: AppConstants.verdeOperativo,
                      seleccionado: _estadoSeleccionado == EstadoEquipo.operativo,
                      onTap: () => setState(() => _estadoSeleccionado = EstadoEquipo.operativo),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'DESCRIPCIÓN *',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppConstants.textoSecundarioOscuro,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _observacionController,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(color: AppConstants.textoClaro, fontSize: 13.5),
                decoration: const InputDecoration(
                  hintText: 'Ej: Pantalla no muestra imagen',
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _guardando ? null : () => Navigator.of(context).pop(false),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _puedeGuardar ? _guardar : null,
                      child: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                            )
                          : const Text('Guardar Reporte'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoOpcion extends StatelessWidget {
  final String texto;
  final Color color;
  final bool seleccionado;
  final VoidCallback onTap;

  const _EstadoOpcion({
    required this.texto,
    required this.color,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: AppConstants.alturaTactilMinima,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: seleccionado ? color.withOpacity(0.18) : AppConstants.superficieOscuraAlt,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: seleccionado ? color : AppConstants.bordeOscuro,
              width: seleccionado ? 1.6 : 1,
            ),
          ),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
              color: seleccionado ? color : AppConstants.textoSecundarioOscuro,
            ),
          ),
        ),
      ),
    );
  }
}