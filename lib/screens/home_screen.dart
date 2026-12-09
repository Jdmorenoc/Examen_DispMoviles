import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/auth_service.dart';
import '../services/producto_service.dart';
import '../theme/app_theme.dart';
import '../widgets/producto_card.dart';
import '../widgets/producto_form.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  final _servicio = ProductoService();
  final _busqueda = TextEditingController();

  List<Producto> _productos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
    _busqueda.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final lista = await _servicio.listar();
      if (mounted) {
        setState(() {
          _productos = lista;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'No se pudieron cargar los productos');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  List<Producto> get _filtrados {
    final q = _busqueda.text.trim().toLowerCase();
    if (q.isEmpty) return _productos;
    return _productos
        .where((p) => p.nombre.toLowerCase().contains(q) || p.categoria.toLowerCase().contains(q))
        .toList();
  }

  void _avisar(String texto, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(texto),
        backgroundColor: error ? AppColors.peligro : AppColors.ok,
        duration: const Duration(seconds: 2),
      ));
  }

  // CREATE
  Future<void> _nuevo() async {
    final creado = await mostrarFormularioProducto(context, onGuardar: _servicio.crear);
    if (creado == null) return;
    setState(() => _productos.insert(0, creado));
    _avisar('Producto creado');
  }

  // UPDATE
  Future<void> _editar(Producto p) async {
    final act = await mostrarFormularioProducto(
      context,
      inicial: p,
      onGuardar: (datos) => _servicio.actualizar(p.id!, datos),
    );
    if (act == null) return;
    setState(() => _productos = [for (final x in _productos) x.id == act.id ? act : x]);
    _avisar('Producto actualizado');
  }

  // DELETE
  Future<void> _eliminar(Producto p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(color: AppColors.peligroSuave, shape: BoxShape.circle),
          child: const Icon(Icons.warning_amber_rounded, color: AppColors.peligro, size: 28),
        ),
        title: const Text('¿Eliminar producto?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19)),
        content: Text('"${p.nombre}" se eliminará de forma permanente.',
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textoSuave)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.peligro),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _servicio.eliminar(p.id!);
      setState(() => _productos.removeWhere((x) => x.id == p.id));
      _avisar('Producto eliminado');
    } catch (_) {
      _avisar('No se pudo eliminar', error: true);
    }
  }

  Future<void> _salir() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres salir?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salir')),
        ],
      ),
    );
    if (ok == true) await _auth.cerrarSesion();
  }

  @override
  Widget build(BuildContext context) {
    final nombre = _auth.nombreUsuario;
    final unidades = _productos.fold<int>(0, (s, p) => s + p.stock);
    final valor = _productos.fold<double>(0, (s, p) => s + p.precio * p.stock);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(gradient: AppColors.degradado, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Mis Productos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        actions: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.primarioSuave,
            child: Text(nombre.isEmpty ? '?' : nombre[0].toUpperCase(),
                style: const TextStyle(color: AppColors.primario, fontWeight: FontWeight.w700)),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded, color: AppColors.textoSuave),
            onPressed: _salir,
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevo,
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: _cargar,
        color: AppColors.primario,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      Text('Hola, $nombre 👋', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
                      const Text('Administra tu inventario de forma rápida y sencilla.',
                          style: TextStyle(color: AppColors.textoSuave, fontSize: 14)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icono: Icons.inventory_2_outlined,
                              titulo: 'Productos',
                              valor: '${_productos.length}',
                              color: AppColors.primario,
                              fondo: AppColors.primarioSuave,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icono: Icons.layers_outlined,
                              titulo: 'Unidades',
                              valor: '$unidades',
                              color: AppColors.azul,
                              fondo: AppColors.azulSuave,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      StatCard(
                        icono: Icons.payments_outlined,
                        titulo: 'Valor del inventario',
                        valor: formatoPesos.format(valor),
                        color: AppColors.ok,
                        fondo: AppColors.okSuave,
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _busqueda,
                        decoration: InputDecoration(
                          hintText: 'Buscar por nombre o categoría…',
                          prefixIcon: const Icon(Icons.search_rounded),
                          fillColor: Colors.white,
                          suffixIcon: _busqueda.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Limpiar',
                                  icon: const Icon(Icons.close_rounded, size: 20),
                                  onPressed: _busqueda.clear,
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                ..._contenido(),
                const SliverToBoxAdapter(child: SizedBox(height: 96)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _contenido() {
    if (_cargando) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator(color: AppColors.primario)),
        ),
      ];
    }
    if (_error != null) {
      return [_vacio(Icons.cloud_off_rounded, _error!, 'Desliza hacia abajo para reintentar.')];
    }
    final lista = _filtrados;
    if (lista.isEmpty) {
      return [
        _productos.isEmpty
            ? _vacio(Icons.inventory_2_outlined, 'Aún no tienes productos', 'Crea el primero con el botón "Nuevo".')
            : _vacio(Icons.search_off_rounded, 'Sin resultados', 'Prueba con otra búsqueda.'),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.builder(
          itemCount: lista.length,
          itemBuilder: (_, i) => ProductoCard(
            key: ValueKey(lista[i].id),
            producto: lista[i],
            onEditar: () => _editar(lista[i]),
            onEliminar: () => _eliminar(lista[i]),
          ),
        ),
      ),
    ];
  }

  Widget _vacio(IconData icono, String titulo, String sub) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(color: AppColors.primarioSuave, borderRadius: BorderRadius.circular(22)),
              child: Icon(icono, color: AppColors.primario, size: 36),
            ),
            const SizedBox(height: 14),
            Text(titulo, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textoSuave)),
          ],
        ),
      ),
    );
  }
}
