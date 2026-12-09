import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/producto.dart';

/// CRUD de la tabla "productos" (ver supabase/schema.sql).
/// Las políticas RLS hacen que cada usuario solo vea y modifique lo suyo,
/// y user_id se llena solo con auth.uid().
class ProductoService {
  final _tabla = Supabase.instance.client.from('productos');

  // READ
  Future<List<Producto>> listar() async {
    final data = await _tabla.select().order('created_at', ascending: false);
    return data.map(Producto.fromMap).toList();
  }

  // CREATE
  Future<Producto> crear(Producto p) async {
    final data = await _tabla.insert(p.toMap()).select().single();
    return Producto.fromMap(data);
  }

  // UPDATE
  Future<Producto> actualizar(String id, Producto p) async {
    final data = await _tabla.update(p.toMap()).eq('id', id).select().single();
    return Producto.fromMap(data);
  }

  // DELETE
  Future<void> eliminar(String id) async {
    await _tabla.delete().eq('id', id);
  }
}
