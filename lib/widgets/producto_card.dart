import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';

final formatoPesos = NumberFormat.currency(
  locale: 'es_CO',
  symbol: '\$',
  decimalDigits: 0,
  customPattern: '¤ #,##0',
);

class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProductoCard({super.key, required this.producto, required this.onEditar, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    final p = producto;
    final (colorStock, textoStock) = p.stock == 0
        ? (AppColors.peligro, 'Agotado')
        : p.stock < 5
            ? (AppColors.aviso, '${p.stock} en stock')
            : (AppColors.ok, '${p.stock} en stock');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: const Color(0xFF29275C).withValues(alpha: 0.06), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onEditar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(color: AppColors.primarioSuave, borderRadius: BorderRadius.circular(14)),
                  child: Center(
                    child: Text(
                      p.nombre.isEmpty ? '?' : p.nombre[0].toUpperCase(),
                      style: const TextStyle(color: AppColors.primario, fontWeight: FontWeight.w700, fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(p.nombre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                          ),
                          const SizedBox(width: 8),
                          Text(formatoPesos.format(p.precio),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primarioSuave,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(p.categoria,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AppColors.primario, fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(textoStock,
                              style: TextStyle(color: colorStock, fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      if (p.descripcion.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(p.descripcion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textoSuave, fontSize: 12.5)),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Opciones',
                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.textoSuave),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  onSelected: (v) => v == 'editar' ? onEditar() : onEliminar(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'editar',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Editar'),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'eliminar',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.delete_outline_rounded, color: AppColors.peligro),
                        title: Text('Eliminar', style: TextStyle(color: AppColors.peligro)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
