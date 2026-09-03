import 'package:flutter/material.dart';
import '../models/salon.dart';
import '../services/equipo_service.dart';
import '../services/salon_service.dart';
import '../utils/app_constants.dart';
import 'equipo_list_screen.dart';
import 'home_screen.dart';
import 'salones_screen.dart';

/// Contenedor raíz de la app: carga (o crea) el "Salón 317" y despliega
/// la barra de navegación inferior con las 3 secciones del mockup:
/// Inicio · Equipos · Salones.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final _salonService = SalonService();
  final _equipoService = EquipoService();

  int _tabActual = 0;
  Salon? _salon;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarSalon();
  }

  Future<void> _cargarSalon() async {
    try {
      final salon = await _salonService.obtenerOCrearSalon(AppConstants.nombreSalonPorDefecto);
      if (!mounted) return;
      setState(() => _salon = salon);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 48, color: AppConstants.rojoFalla),
                  const SizedBox(height: 12),
                  const Text(
                    'No fue posible conectar con Supabase',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12.5, color: AppConstants.grisTexto),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Revisa supabaseUrl / supabaseAnonKey en lib/config/supabase_config.dart',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppConstants.grisTexto),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _error = null);
                      _cargarSalon();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_salon == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final salon = _salon!;
    final screens = [
      HomeScreen(
        salon: salon,
        equipoService: _equipoService,
        onIrAEquipos: () => setState(() => _tabActual = 1),
      ),
      EquipoListScreen(salon: salon, equipoService: _equipoService),
      SalonesScreen(salonActual: salon, equipoService: _equipoService),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabActual, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabActual,
        onTap: (i) => setState(() => _tabActual = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.computer_rounded), label: 'Equipos'),
          BottomNavigationBarItem(icon: Icon(Icons.meeting_room_rounded), label: 'Salones'),
        ],
      ),
    );
  }
}
