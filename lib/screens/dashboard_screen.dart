import 'package:flutter/material.dart';
import '../main.dart';
import '../models/movimiento.dart';
import '../services/api_service.dart';
import '../services/seeder_service.dart';
import '../widgets/resumen_card.dart';
import '../widgets/movimiento_tile.dart';
import '../widgets/empty_state.dart';

/// Dashboard with totals, current balance, and recent movements.
class DashboardScreen extends StatefulWidget {
  /// Opens the movement form from the parent navigation shell.
  final VoidCallback? onAgregar;

  /// Switches to the history tab when the user wants the full list.
  final VoidCallback? onVerHistorial;

  const DashboardScreen({
    super.key,
    this.onAgregar,
    this.onVerHistorial,
  });

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

/// Public state so the navigation shell can refresh dashboard data.
class DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  late Future<List<Movimiento>> _futureMovimientos;
  bool _sembrando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void reload() => _cargar();

  void _cargar() {
    setState(() {
      _futureMovimientos = _api.getMovimientos();
    });
  }

  Future<void> _sembrarDatos() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cargar datos de ejemplo'),
        content: const Text(
          'Esto eliminará todos los registros actuales y cargará datos de ejemplo realistas.\n\n¿Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cargar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _sembrando = true);
    try {
      await SeederService().sembrar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Datos de ejemplo cargados.'),
            backgroundColor: AppColors.emerald,
          ),
        );
        _cargar();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al cargar datos. Intenta de nuevo.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sembrando = false);
    }
  }

  double _total(List<Movimiento> lista, String tipo) => lista
      .where((m) => m.tipo == tipo)
      .fold(0.0, (sum, m) => sum + m.monto);

  List<Movimiento> _ultimos(List<Movimiento> lista) {
    final sorted = [...lista]..sort((a, b) => b.fecha.compareTo(a.fecha));
    return sorted.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cashlee'),
        centerTitle: false,
        backgroundColor: AppColors.background,
        actions: [
          if (_sembrando)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.seafoam,
                  ),
                ),
              ),
            )
          else
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              color: AppColors.surfaceHigh,
              onSelected: (v) {
                if (v == 'seed') _sembrarDatos();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'seed',
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          size: 18, color: AppColors.seafoam),
                      SizedBox(width: 10),
                      Text('Cargar datos de ejemplo'),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<Movimiento>>(
        future: _futureMovimientos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.seafoam),
            );
          }
          if (snapshot.hasError) {
            return EmptyState(
              mensaje:
                  'No se pudo conectar con el servidor.\nVerifica tu conexión e intenta de nuevo.',
              icono: Icons.wifi_off_rounded,
              onRetry: _cargar,
            );
          }
          final movimientos = snapshot.data ?? [];
          if (movimientos.isEmpty) {
            return EmptyState(
              mensaje:
                  'Aún no hay movimientos.\n¡Agrega el primero!',
              icono: Icons.savings_outlined,
              onRetry: _cargar,
              onSeed: _sembrarDatos,
            );
          }

          final gastos = _total(movimientos, 'Gasto');
          final ahorros = _total(movimientos, 'Ahorro');
          final deudas = _total(movimientos, 'Deuda');
          final balance = ahorros - gastos - deudas;
          final ultimos = _ultimos(movimientos);

          return RefreshIndicator(
            color: AppColors.seafoam,
            onRefresh: () async => _cargar(),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  padding: const EdgeInsets.symmetric(
                      vertical: 24, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.emerald, Color(0xFF0B5C38)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.seafoam.withAlpha(40),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(60),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BALANCE ACTUAL',
                        style: TextStyle(
                          color: AppColors.seafoam,
                          fontSize: 11,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '\$${balance.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: balance >= 0
                              ? Colors.white
                              : AppColors.gastoColor,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${movimientos.length} movimiento${movimientos.length == 1 ? '' : 's'} registrado${movimientos.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 10),
                  child: Text(
                    'RESUMEN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textLabel,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.95,
                    children: [
                      ResumenCard(
                        titulo: 'Gastos',
                        monto: gastos,
                        color: AppColors.gastoColor,
                        icono: Icons.arrow_upward_rounded,
                      ),
                      ResumenCard(
                        titulo: 'Ahorros',
                        monto: ahorros,
                        color: AppColors.ahorroColor,
                        icono: Icons.savings_rounded,
                      ),
                      ResumenCard(
                        titulo: 'Deudas',
                        monto: deudas,
                        color: AppColors.deudaColor,
                        icono: Icons.account_balance_wallet_rounded,
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ÚLTIMOS MOVIMIENTOS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLabel,
                          letterSpacing: 1.2,
                        ),
                      ),
                      if (movimientos.length > 5)
                        TextButton(
                          onPressed: widget.onVerHistorial,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Ver todos',
                            style: TextStyle(
                              color: AppColors.seafoam,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ...ultimos.map(
                  (m) => MovimientoTile(
                    movimiento: m,
                    onTap: widget.onVerHistorial,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }
}
