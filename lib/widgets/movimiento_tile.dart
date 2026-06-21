import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/movimiento.dart';

/// List item for a movement with optional edit/delete actions.
class MovimientoTile extends StatelessWidget {
  final Movimiento movimiento;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool isDeleting;

  const MovimientoTile({
    super.key,
    required this.movimiento,
    this.onEdit,
    this.onDelete,
    this.onTap,
    this.isDeleting = false,
  });

  Color _colorForTipo(String tipo) {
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

  IconData _iconForTipo(String tipo) {
    switch (tipo) {
      case 'Gasto':
        return Icons.arrow_upward_rounded;
      case 'Ahorro':
        return Icons.savings_rounded;
      case 'Deuda':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.attach_money_rounded;
    }
  }

  String _formatFecha(String fecha) {
    try {
      final dt = DateTime.parse(fecha);
      return DateFormat('dd MMM yyyy', 'es').format(dt);
    } catch (_) {
      return fecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForTipo(movimiento.tipo);
    return GestureDetector(
      onTap: isDeleting ? null : onTap,
      child: AnimatedOpacity(
        opacity: isDeleting ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withAlpha(160), width: 1.2),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            leading: CircleAvatar(
              backgroundColor: color.withAlpha(22),
              child:
                  Icon(_iconForTipo(movimiento.tipo), color: color, size: 20),
            ),
            title: Text(
              movimiento.descripcion,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withAlpha(18),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      movimiento.tipo,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatFecha(movimiento.fecha),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${movimiento.monto.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                if (isDeleting) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ] else if (onEdit != null || onDelete != null) ...[
                  const SizedBox(width: 2),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert,
                        size: 18, color: Colors.grey[500]),
                    color: AppColors.surfaceHigh,
                    onSelected: (value) {
                      if (value == 'edit') onEdit?.call();
                      if (value == 'delete') onDelete?.call();
                    },
                    itemBuilder: (_) => [
                      if (onEdit != null)
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined,
                                  size: 18, color: AppColors.seafoam),
                              SizedBox(width: 8),
                              Text('Editar'),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline,
                                  size: 18, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Eliminar',
                                  style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
