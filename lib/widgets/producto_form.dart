import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import 'boton_degradado.dart';
import 'mensaje.dart';

/// Hoja inferior para crear o editar un producto.
/// Devuelve el producto guardado (o null si se cancela).
Future<Producto?> mostrarFormularioProducto(
  BuildContext context, {
  Producto? inicial,
  required Future<Producto> Function(Producto datos) onGuardar,
}) {
  return showModalBottomSheet<Producto>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (_) => _ProductoForm(inicial: inicial, onGuardar: onGuardar),
  );
}

class _ProductoForm extends StatefulWidget {
  final Producto? inicial;
  final Future<Producto> Function(Producto datos) onGuardar;

  const _ProductoForm({this.inicial, required this.onGuardar});

  @override
  State<_ProductoForm> createState() => _ProductoFormState();
}

class _ProductoFormState extends State<_ProductoForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.inicial?.nombre);
  late final _categoria = TextEditingController(text: widget.inicial?.categoria);
  late final _precio = TextEditingController(text: widget.inicial == null ? '' : _num(widget.inicial!.precio));
  late final _stock = TextEditingController(text: widget.inicial?.stock.toString());
  late final _descripcion = TextEditingController(text: widget.inicial?.descripcion);

  bool _guardando = false;
  String? _error;

  bool get _editando => widget.inicial != null;

  static String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [_nombre, _categoria, _precio, _stock, _descripcion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final guardado = await widget.onGuardar(Producto(
        nombre: _nombre.text,
        categoria: _categoria.text,
        precio: double.parse(_precio.text.replaceAll(',', '.')),
        stock: int.parse(_stock.text),
        descripcion: _descripcion.text,
      ));
      if (mounted) Navigator.pop(context, guardado);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'No se pudo guardar: $e';
          _guardando = false;
        });
      }
    }
  }

  InputDecoration _deco(String hint, IconData icono) =>
      InputDecoration(hintText: hint, prefixIcon: Icon(icono));

  Widget _etiqueta(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 2),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    final teclado = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, teclado + 22),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_editando ? 'Editar producto' : 'Nuevo producto',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              _etiqueta('Nombre'),
              TextFormField(
                controller: _nombre,
                autofocus: !_editando,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: _deco('Ej. Audífonos Bluetooth', Icons.label_outline_rounded),
                validator: (v) => (v ?? '').trim().isEmpty ? 'El nombre es obligatorio' : null,
              ),
              const SizedBox(height: 14),
              _etiqueta('Categoría'),
              TextFormField(
                controller: _categoria,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: _deco('Ej. Tecnología', Icons.category_outlined),
                validator: (v) => (v ?? '').trim().isEmpty ? 'La categoría es obligatoria' : null,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _etiqueta('Precio'),
                        TextFormField(
                          controller: _precio,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textInputAction: TextInputAction.next,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                          decoration: _deco('0', Icons.attach_money_rounded),
                          validator: (v) {
                            final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                            return n == null || n < 0 ? 'Precio inválido' : null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _etiqueta('Stock'),
                        TextFormField(
                          controller: _stock,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: _deco('0', Icons.inventory_outlined),
                          validator: (v) => int.tryParse(v ?? '') == null ? 'Stock inválido' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _etiqueta('Descripción (opcional)'),
              TextFormField(
                controller: _descripcion,
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Detalles del producto'),
              ),
              if (_error != null) ...[const SizedBox(height: 14), Mensaje(_error!)],
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.fondo,
                          foregroundColor: AppColors.texto,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _guardando ? null : () => Navigator.pop(context),
                        child: const Text('Cancelar', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: BotonDegradado(
                      texto: _editando ? 'Guardar cambios' : 'Crear producto',
                      cargando: _guardando,
                      onPressed: _guardar,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
