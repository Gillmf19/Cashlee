/// Financial movement stored in MockAPI.
///
/// [tipo] must be one of: `Gasto`, `Ahorro`, or `Deuda`.
class Movimiento {
  final String id;
  final String tipo;
  final String descripcion;
  final double monto;
  final String fecha;

  Movimiento({
    required this.id,
    required this.tipo,
    required this.descripcion,
    required this.monto,
    required this.fecha,
  });

  /// Builds a [Movimiento] from the MockAPI JSON payload.
  factory Movimiento.fromJson(Map<String, dynamic> json) {
    return Movimiento(
      id: json['id'].toString(),
      tipo: json['tipo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      monto: double.tryParse(json['monto'].toString()) ?? 0.0,
      fecha: json['fecha'] ?? '',
    );
  }

  /// Converts the movement into the JSON body expected by MockAPI.
  Map<String, dynamic> toJson() {
    return {
      'tipo': tipo,
      'descripcion': descripcion,
      'monto': monto,
      'fecha': fecha,
    };
  }
}
