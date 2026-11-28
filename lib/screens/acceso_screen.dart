import 'package:flutter/material.dart';
import '../models/point_zero_state.dart';
import 'ayuda_screen.dart';
import 'main_screen.dart';

class AccesoScreen extends StatelessWidget {
  const AccesoScreen({super.key});

  static const Color verdeBosque = Color(0xFF145A3E);
  static const Color verdeLima = Color(0xFFC3E86D);

  void _mostrarFormularioAcceso(BuildContext context, {required bool esRegistro}) {
    final nombreCtrl = TextEditingController(
      text: esRegistro ? '' : 'Jonathan Maldonado',
    );
    final correoCtrl = TextEditingController(
      text: esRegistro ? '' : 'jonathan@pointzero.mx',
    );
    final passCtrl = TextEditingController(text: '123456');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                esRegistro ? 'Crear cuenta' : 'Iniciar sesión',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF151917),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                esRegistro
                    ? 'Regístrate para guardar tus platillos y pedidos.'
                    : 'Ingresa tus datos para continuar en Point Zero.',
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 18),
              if (esRegistro) ...[
                TextField(
                  controller: nombreCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nombre completo',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: correoCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verdeBosque,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    PointZeroState.instance.iniciarSesion(
                      nombre: nombreCtrl.text,
                      correo: correoCtrl.text,
                    );
                    Navigator.pop(ctx);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const MainScreen()),
                    );
                  },
                  child: Text(
                    esRegistro ? 'Registrarme y entrar' : 'Entrar ahora',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Barra superior
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: verdeBosque,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'P',
                      style: TextStyle(
                        color: verdeLima,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Point Zero',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF151917),
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AyudaScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE3E7E4)),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '?',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xFF151917),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Logo central grande
              Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  color: const Color(0xFF216D4D),
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'P',
                  style: TextStyle(
                    color: verdeLima,
                    fontSize: 68,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'TU COCINA FAVORITA,\nCERCA',
                      style: TextStyle(
                        color: verdeBosque,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Pide rico.\nVive ligero.',
                      style: TextStyle(
                        fontSize: 34,
                        height: 1.12,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF151917),
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Descubre platillos frescos de tus restaurantes locales.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF6B726E),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Botón Iniciar sesión
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verdeBosque,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () =>
                      _mostrarFormularioAcceso(context, esRegistro: false),
                  child: const Text(
                    'Iniciar sesión',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Botón Crear cuenta
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF151917),
                    side: const BorderSide(color: Color(0xFFE2E6E3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () =>
                      _mostrarFormularioAcceso(context, esRegistro: true),
                  child: const Text(
                    'Crear cuenta',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Al continuar aceptas los Términos de uso y la Política de privacidad.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Color(0xFF8C938F)),
              ),
              const SizedBox(height: 8),
              const Text(
                'POINT ZERO · CANCÚN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Color(0xFF9EA5A1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}