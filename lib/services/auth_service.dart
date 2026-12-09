import 'package:supabase_flutter/supabase_flutter.dart';

/// Resultado del registro: si Supabase exige confirmar el correo,
/// la cuenta se crea pero todavía no hay sesión.
enum ResultadoRegistro { conSesion, requiereConfirmacion }

class AuthService {
  final _auth = Supabase.instance.client.auth;

  User? get usuarioActual => _auth.currentUser;
  Stream<AuthState> get cambios => _auth.onAuthStateChange;

  String get nombreUsuario {
    final u = usuarioActual;
    if (u == null) return '';
    final nombre = (u.userMetadata?['nombre'] as String?)?.trim() ?? '';
    return nombre.isNotEmpty ? nombre : (u.email ?? '').split('@').first;
  }

  Future<void> iniciarSesion(String email, String password) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw traducir(e.message);
    }
  }

  Future<ResultadoRegistro> registrar(String nombre, String email, String password) async {
    try {
      final res = await _auth.signUp(
        email: email,
        password: password,
        data: {'nombre': nombre},
      );
      return res.session == null ? ResultadoRegistro.requiereConfirmacion : ResultadoRegistro.conSesion;
    } on AuthException catch (e) {
      throw traducir(e.message);
    }
  }

  Future<void> cerrarSesion() => _auth.signOut();

  static String traducir(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('invalid login')) return 'Correo o contraseña incorrectos';
    if (m.contains('already registered')) return 'Ya existe una cuenta con ese correo';
    if (m.contains('email not confirmed')) return 'Debes confirmar tu correo antes de entrar';
    if (m.contains('password should be')) return 'La contraseña debe tener al menos 6 caracteres';
    if (m.contains('is invalid')) return 'Ese correo no es válido, usa un correo real';
    if (m.contains('rate limit')) return 'Demasiados intentos, espera un momento';
    if (m.contains('not authorized')) return 'No se pudo enviar el correo de confirmación';
    return msg;
  }
}
