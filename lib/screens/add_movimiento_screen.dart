import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/movimiento.dart';
import '../services/api_service.dart';

/// Form screen used for both creating and editing movements.
class AddMovimientoScreen extends StatefulWidget {
  /// Existing movement when editing; `null` when creating a new one.
  final Movimiento? movimiento;

  const AddMovimientoScreen({super.key, this.movimiento});

  @override
  State<AddMovimientoScreen> createState() => _AddMovimientoScreenState();
}

class _AddMovimientoScreenState extends State<AddMovimientoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();

  String _tipoSeleccionado = 'Gasto';
  DateTime _fechaSeleccionada = DateTime.now();
  bool _guardando = false;

  bool get _esEdicion => widget.movimiento != null;

  static const List<Map<String, dynamic>> _tipos = [
    {'label': 'Gasto', 'icono': Icons.arrow_upward_rounded},
    {'label': 'Ahorro', 'icono': Icons.savings_rounded},
    {'label': 'Deuda', 'icono': Icons.account_balance_wallet_rounded},
  ];

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final m = widget.movimiento!;
      _descripcionController.text = m.descripcion;
      _montoController.text = m.monto == m.monto.truncateToDouble()
          ? m.monto.toInt().toString()
          : m.monto.toString();
      _tipoSeleccionado = m.tipo;
      try {
        _fechaSeleccionada = DateTime.parse(m.fecha);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  Color _colorTipo(String tipo) {
    switch (tipo) {
      case 'Gasto':
        return AppColors.gastoColor;
      case 'Ahorro':
        return AppColors.ahorroColor;
      case 'Deuda':
        return AppColors.deudaColor;
      default:
        return Colors.grey;
    }
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.seafoam,
            onPrimary: AppColors.emerald,
            surface: AppColors.surfaceHigh,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _fechaSeleccionada = picked);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final monto = double.tryParse(_montoController.text.trim()) ?? 0;
    if (monto <= 0) {
      _mostrarError('El monto debe ser mayor a cero.');
      return;
    }

    setState(() => _guardando = true);

    final movimiento = Movimiento(
      id: widget.movimiento?.id ?? '',
      tipo: _tipoSeleccionado,
      descripcion: _descripcionController.text.trim(),
      monto: monto,
      fecha: DateFormat('yyyy-MM-dd').format(_fechaSeleccionada),
    );

    try {
      final api = ApiService();
      if (_esEdicion) {
        await api.updateMovimiento(widget.movimiento!.id, movimiento);
      } else {
        await api.createMovimiento(movimiento);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_esEdicion
                ? 'Movimiento actualizado.'
                : 'Movimiento guardado.'),
            backgroundColor: AppColors.emerald,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _mostrarError('No se pudo guardar. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Movimiento' : 'Nuevo Movimiento'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'TIPO DE MOVIMIENTO',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLabel,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: _tipos.map((t) {
                  final tipo = t['label'] as String;
                  final icono = t['icono'] as IconData;
                  final seleccionado = _tipoSeleccionado == tipo;
                  final color = _colorTipo(tipo);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _tipoSeleccionado = tipo),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: seleccionado
                                ? color.withAlpha(40)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: seleccionado
                                  ? color
                                  : color.withAlpha(60),
                              width: seleccionado ? 1.5 : 1,
                            ),
                            boxShadow: seleccionado
                                ? [
                                    BoxShadow(
                                      color: color.withAlpha(60),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    )
                                  ]
                                : [],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                icono,
                                color: seleccionado ? Colors.white : color,
                                size: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tipo,
                                style: TextStyle(
                                  color: seleccionado ? Colors.white : color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              const Text(
                'DESCRIPCIÓN',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLabel,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descripcionController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ej. Gasolina, Renta, Ahorro mensual...',
                  prefixIcon: Icon(Icons.notes_rounded,
                      color: AppColors.emerald, size: 20),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'La descripción es obligatoria.'
                        : null,
              ),
              const SizedBox(height: 20),

              const Text(
                'MONTO',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLabel,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _montoController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixText: '\$ ',
                  prefixIcon: Icon(Icons.attach_money_rounded,
                      color: AppColors.emerald, size: 20),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'El monto es obligatorio.';
                  }
                  final n = double.tryParse(v.trim());
                  if (n == null) return 'Ingresa un número válido.';
                  if (n <= 0) return 'El monto debe ser mayor a cero.';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'FECHA',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLabel,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _seleccionarFecha,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 18, color: AppColors.seafoam),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('dd / MM / yyyy')
                            .format(_fechaSeleccionada),
                        style: const TextStyle(
                            fontSize: 15, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 36),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: AppColors.emerald.withAlpha(80),
                  ),
                  child: _guardando
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          _esEdicion ? 'Actualizar' : 'Guardar',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
