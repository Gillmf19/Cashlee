import 'package:flutter/material.dart';
import '../main.dart';
import 'dashboard_screen.dart';
import 'historial_screen.dart';
import 'add_movimiento_screen.dart';

/// Hosts the main app tabs and keeps dashboard/history state in sync.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tabIndex = 0;
  final _dashboardKey = GlobalKey<DashboardScreenState>();
  final _historialKey = GlobalKey<HistorialScreenState>();

  void _recargarTodo() {
    _dashboardKey.currentState?.reload();
    _historialKey.currentState?.reload();
  }

  Future<void> _abrirAgregar() async {
    final creado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddMovimientoScreen()),
    );
    if (creado == true) _recargarTodo();
  }

  void _onNavTap(int navIndex) {
    if (navIndex == 1) {
      _abrirAgregar();
      return;
    }
    final nuevoTab = navIndex == 0 ? 0 : 1;
    if (nuevoTab == 0 && _tabIndex != 0) {
      _dashboardKey.currentState?.reload();
    }
    setState(() => _tabIndex = nuevoTab);
  }

  int get _navIndex => _tabIndex == 0 ? 0 : 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          DashboardScreen(
            key: _dashboardKey,
            onAgregar: _abrirAgregar,
            onVerHistorial: () => setState(() => _tabIndex = 1),
          ),
          HistorialScreen(
            key: _historialKey,
            onAgregar: _abrirAgregar,
            onMovimientoChanged: _recargarTodo,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.seafoam.withAlpha(30),
              width: 0.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _navIndex,
          onDestinationSelected: _onNavTap,
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: AppColors.emerald.withAlpha(90),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 68,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.textSecondary),
              selectedIcon: Icon(Icons.home_rounded, color: Colors.white),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded,
                  color: AppColors.seafoam),
              selectedIcon: Icon(Icons.add_circle_rounded,
                  color: AppColors.seafoam),
              label: 'Agregar',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined, color: AppColors.textSecondary),
              selectedIcon: Icon(Icons.history_rounded, color: Colors.white),
              label: 'Historial',
            ),
          ],
        ),
      ),
    );
  }
}
