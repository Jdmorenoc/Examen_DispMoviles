import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Botón principal con degradado morado y estado de carga.
class BotonDegradado extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;
  final IconData? icono;
  final bool expandido;

  const BotonDegradado({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cargando = false,
    this.icono,
    this.expandido = true,
  });

  @override
  Widget build(BuildContext context) {
    final contenido = cargando
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[Icon(icono, color: Colors.white, size: 20), const SizedBox(width: 6)],
              Text(texto, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          );

    return Opacity(
      opacity: onPressed == null && !cargando ? 0.6 : 1,
      child: Container(
        width: expandido ? double.infinity : null,
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.degradado,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: AppColors.primario.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: cargando ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(child: contenido),
            ),
          ),
        ),
      ),
    );
  }
}
