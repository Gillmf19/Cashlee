import 'package:flutter/material.dart';
import '../main.dart';
import '../models/movimiento.dart';
import '../services/api_service.dart';
import '../widgets/movimiento_tile.dart';
import '../widgets/empty_state.dart';
import 'add_movimiento_screen.dart';

/// History screen with movement filters, edit, and delete actions.
class HistorialScreen extends StatefulWidget {
  /// Opens the movement form from the parent navigation shell.
  final VoidCallback? onAgregar;

  /// Notifies the parent when a create/update/delete requires refresh.
  final VoidCallback? onMovimientoChanged;

  const HistorialScreen({
    super.key,
    this.onAgregar,
    this.onMovimientoChanged,
  });

  @override
  State<HistorialScreen> createState() => HistorialScreenState();
}

/// Public state so the navigation shell can refresh history data.
class HistorialScreenState extends State<HistorialScreen> {
  final ApiService _api = ApiService();
  late Future<List<Movimiento>> _futureMovimientos;
  String _filtro = 'Todos';
  String? _deletingId;

  static const List<String> _filtros = ['Todos', 'Gasto', 'Ahorro', 'Deuda'];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void reload() => _cargar();

  void _cargar() {
    setState(() {
      _futureMovimientos = _api.getMovimientos().then((lista) {
        lista.sort((a, b) => b.fecha.compareTo(a.fecha));
        return lista;
      });
    });
  }

  Future<void> _confirmarEliminar(Movimiento m) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: Text(
          '¿Deseas eliminar "${m.descripcion}"?\nEsta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _deletingId = m.id);
    try {
      await _api.deleteMovimiento(m.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Movimiento eliminado.'),
            backgroundColor: Colors.red,
          ),
        );
        widget.onMovimientoChanged?.call();
        _cargar();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo eliminar. Intenta de nuevo.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  Future<void> _editar(Movimiento m) async {
    final actualizado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddMovimientoScreen(movimiento: m)),
    );
    if (actualizado == true) {
      widget.onMovimientoChanged?.call();
      _cargar();
    }
  }

  Color _colorFiltro(String filtro) {
    switch (filtro) {
      case 'Gasto':
        return AppColors.gastoColor;
      case 'Ahorro':
        return AppColors.ahorroColor;
      case 'Deuda':
        return AppColors.deudaColor;
      default:
        return AppColors.seafoam;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Historial'),
        backgroundColor: AppColors.background,
        automaticallyImplyLeading: false,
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

          final todos = snapshot.data ?? [];
          if (todos.isEmpty) {
            return const EmptyState(
              mensaje: 'No hay movimientos registrados.',
              icono: Icons.inbox_rounded,
            );
          }

          final filtrados = _filtro == 'Todos'
              ? todos
              : todos.where((m) => m.tipo == _filtro).toList();

          return RefreshIndicator(
            color: AppColors.seafoam,
            onRefresh: () async => _cargar(),
            child: Column(
              children: [
                SizedBox(
                  height: 52,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    itemCount: _filtros.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final f = _filtros[i];
                      final seleccionado = _filtro == f;
                      final color = _colorFiltro(f);
                      return GestureDetector(
                        onTap: () => setState(() => _filtro = f),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 0),
                          decoration: BoxDecoration(
                            color: seleccionado
                                ? color.withAlpha(40)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: seleccionado
                                  ? color
                                  : color.withAlpha(60),
                              width: seleccionado ? 1.5 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              f,
                              style: TextStyle(
                                color: seleccionado ? color : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: seleccionado
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                if (filtrados.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
                    child: Row(
                      children: [
                        Text(
                          '${filtrados.length} registro${filtrados.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: filtrados.isEmpty
                      ? EmptyState(
                          mensaje:
                              'No hay movimientos de tipo "$_filtro".',
                          icono: Icons.filter_list_off_rounded,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 4, bottom: 24),
                          itemCount: filtrados.length,
                          itemBuilder: (_, i) => MovimientoTile(
                            movimiento: filtrados[i],
                            isDeleting: _deletingId == filtrados[i].id,
                            onEdit: () => _editar(filtrados[i]),
                            onDelete: () => _confirmarEliminar(filtrados[i]),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
