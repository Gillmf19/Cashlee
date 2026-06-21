import 'package:flutter/material.dart';
import '../main.dart';

/// Reusable empty/error state with optional retry and demo-data actions.
class EmptyState extends StatelessWidget {
  final String mensaje;
  final IconData icono;
  final VoidCallback? onRetry;
  final VoidCallback? onSeed;

  const EmptyState({
    super.key,
    required this.mensaje,
    this.icono = Icons.inbox_rounded,
    this.onRetry,
    this.onSeed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.emerald.withAlpha(12),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 56, color: AppColors.emerald.withAlpha(80)),
            ),
            const SizedBox(height: 20),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF6B7B72),
                height: 1.6,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reintentar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.emerald,
                  side: const BorderSide(color: AppColors.emerald),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
            if (onSeed != null) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onSeed,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Cargar datos de ejemplo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
