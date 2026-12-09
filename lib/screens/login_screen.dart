import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boton_degradado.dart';
import '../widgets/mensaje.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmar = TextEditingController();

  bool _esRegistro = false;
  bool _verPass = false;
  bool _enviando = false;
  String? _error;
  String? _aviso;

  static final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _password.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  void _cambiarModo() {
    setState(() {
      _esRegistro = !_esRegistro;
      _error = null;
      _aviso = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _aviso = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _enviando = true);
    final email = _email.text.trim().toLowerCase();
    try {
      if (_esRegistro) {
        final r = await _auth.registrar(_nombre.text.trim(), email, _password.text);
        if (r == ResultadoRegistro.requiereConfirmacion && mounted) {
          setState(() {
            _esRegistro = false;
            _aviso = 'Cuenta creada. Revisa tu correo para confirmarla y luego inicia sesión.';
          });
        }
        // Si hay sesión, el AuthGate cambia solo a la pantalla de inicio.
      } else {
        await _auth.iniciarSesion(email, _password.text);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6D5DFC), Color(0xFF8F63D8), Color(0xFFB06AB3)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(top: -120, left: -120, child: _Burbuja(380)),
            const Positioned(bottom: -100, right: -80, child: _Burbuja(300)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: _tarjeta(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjeta() {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(color: const Color(0xFF29275C).withValues(alpha: 0.2), blurRadius: 50, offset: const Offset(0, 24)),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                gradient: AppColors.degradado,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: AppColors.primario.withValues(alpha: 0.4), blurRadius: 22, offset: const Offset(0, 10)),
                ],
              ),
              child: const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _esRegistro ? 'Crear cuenta' : '¡Bienvenido!',
                key: ValueKey(_esRegistro),
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _esRegistro ? 'Regístrate para gestionar tus productos' : 'Inicia sesión para continuar',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textoSuave, fontSize: 14),
            ),
            const SizedBox(height: 26),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: Column(
                children: [
                  if (_esRegistro) ...[
                    TextFormField(
                      controller: _nombre,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Nombre completo',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v ?? '').trim().length < 2 ? 'Escribe tu nombre' : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      hintText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                    validator: (v) => _emailRe.hasMatch((v ?? '').trim()) ? null : 'Escribe un correo válido',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: !_verPass,
                    textInputAction: _esRegistro ? TextInputAction.next : TextInputAction.done,
                    onFieldSubmitted: (_) => _esRegistro ? null : _enviar(),
                    decoration: InputDecoration(
                      hintText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        tooltip: _verPass ? 'Ocultar contraseña' : 'Mostrar contraseña',
                        icon: Icon(_verPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppColors.textoSuave, size: 20),
                        onPressed: () => setState(() => _verPass = !_verPass),
                      ),
                    ),
                    validator: (v) => (v ?? '').length < 6 ? 'Mínimo 6 caracteres' : null,
                  ),
                  if (_esRegistro) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmar,
                      obscureText: !_verPass,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _enviar(),
                      decoration: const InputDecoration(
                        hintText: 'Confirmar contraseña',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                      validator: (v) => v != _password.text ? 'Las contraseñas no coinciden' : null,
                    ),
                  ],
                ],
              ),
            ),
            if (_error != null) ...[const SizedBox(height: 14), Mensaje(_error!)],
            if (_aviso != null) ...[const SizedBox(height: 14), Mensaje(_aviso!, esError: false)],
            const SizedBox(height: 20),
            BotonDegradado(
              texto: _esRegistro ? 'Registrarme' : 'Iniciar sesión',
              cargando: _enviando,
              onPressed: _enviar,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_esRegistro ? '¿Ya tienes cuenta?' : '¿No tienes cuenta?',
                    style: const TextStyle(color: AppColors.textoSuave, fontSize: 14)),
                TextButton(
                  onPressed: _enviando ? null : _cambiarModo,
                  child: Text(
                    _esRegistro ? 'Inicia sesión' : 'Regístrate',
                    style: const TextStyle(color: AppColors.primario, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  final double tam;
  const _Burbuja(this.tam);

  @override
  Widget build(BuildContext context) => Container(
        width: tam,
        height: tam,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12)),
      );
}
