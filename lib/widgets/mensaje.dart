import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Caja de mensaje de error (rojo) o de éxito (verde).
class Mensaje extends StatelessWidget {
  final String texto;
  final bool esError;

  const Mensaje(this.texto, {super.key, this.esError = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: esError ? AppColors.peligroSuave : AppColors.okSuave,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(esError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              size: 18, color: esError ? AppColors.peligro : AppColors.ok),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto,
                style: TextStyle(fontSize: 13, color: esError ? AppColors.peligro : AppColors.ok)),
          ),
        ],
      ),
    );
  }
}
