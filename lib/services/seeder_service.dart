import 'api_service.dart';
import '../models/movimiento.dart';

/// Replaces MockAPI data with a small, realistic demo dataset.
class SeederService {
  final ApiService _api = ApiService();

  static const List<Map<String, dynamic>> _datos = [
    {'tipo': 'Gasto', 'descripcion': 'Renta', 'monto': 6500.00, 'fecha': '2026-06-01'},
    {'tipo': 'Ahorro', 'descripcion': 'Fondo de emergencia', 'monto': 3000.00, 'fecha': '2026-06-01'},
    {'tipo': 'Deuda', 'descripcion': 'Préstamo personal', 'monto': 8000.00, 'fecha': '2026-06-02'},
    {'tipo': 'Gasto', 'descripcion': 'Netflix', 'monto': 199.00, 'fecha': '2026-06-05'},
    {'tipo': 'Ahorro', 'descripcion': 'Inversión mensual', 'monto': 2000.00, 'fecha': '2026-06-07'},
    {'tipo': 'Deuda', 'descripcion': 'Tarjeta de crédito', 'monto': 4500.00, 'fecha': '2026-06-08'},
    {'tipo': 'Gasto', 'descripcion': 'Supermercado', 'monto': 1250.50, 'fecha': '2026-06-10'},
    {'tipo': 'Gasto', 'descripcion': 'Restaurante', 'monto': 450.00, 'fecha': '2026-06-12'},
    {'tipo': 'Gasto', 'descripcion': 'Gasolina', 'monto': 800.00, 'fecha': '2026-06-15'},
    {'tipo': 'Ahorro', 'descripcion': 'Ahorro vacaciones', 'monto': 1500.00, 'fecha': '2026-06-18'},
  ];

  /// Clears current movements and loads the predefined sample movements.
  Future<void> sembrar() async {
    final existentes = await _api.getMovimientos();
    await Future.wait(existentes.map((m) => _api.deleteMovimiento(m.id)));
    for (final d in _datos) {
      await _api.createMovimiento(
        Movimiento(
          id: '',
          tipo: d['tipo'] as String,
          descripcion: d['descripcion'] as String,
          monto: (d['monto'] as num).toDouble(),
          fecha: d['fecha'] as String,
        ),
      );
    }
  }
}
