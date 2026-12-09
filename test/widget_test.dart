import 'package:examen_disp_moviles/models/producto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Producto se convierte desde y hacia Map', () {
    final p = Producto.fromMap({
      'id': 'abc',
      'nombre': 'Teclado',
      'categoria': 'Tecnología',
      'precio': 250000,
      'stock': 3,
      'descripcion': null,
      'created_at': '2026-12-09T10:00:00Z',
    });
    expect(p.precio, 250000.0);
    expect(p.descripcion, '');
    expect(p.toMap(), {
      'nombre': 'Teclado',
      'categoria': 'Tecnología',
      'precio': 250000.0,
      'stock': 3,
      'descripcion': '',
    });
  });
}
