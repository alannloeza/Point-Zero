import 'package:flutter/material.dart';
import '../models/point_zero_state.dart';
import 'acceso_screen.dart';
import 'ayuda_screen.dart';
import 'direcciones_screen.dart';
import 'editar_perfil_screen.dart';
import 'main_screen.dart';
import 'metodos_pago_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);
  static const Color verdeLima = Color(0xFFC3E86D);

  String _telefono = '';
  String _direccion = '';
  String _metodoPago = 'Efectivo';

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: verdeBosque,
        ),
      );
  }

  Future<void> _editarPerfil() async {
    final usuario = PointZeroState.instance.usuarioActual;
    final datos =
        await Navigator.push<({String nombre, String correo, String telefono})>(
      context,
      MaterialPageRoute(
        builder: (_) => EditarPerfilScreen(
          nombre: usuario.nombre,
          correo: usuario.correo,
          telefono: _telefono,
        ),
      ),
    );
    if (!mounted || datos == null) return;

    PointZeroState.instance.iniciarSesion(
      nombre: datos.nombre,
      correo: datos.correo,
    );
    setState(() => _telefono = datos.telefono);
    _avisar('Tus datos se actualizaron.');
  }

  Future<void> _editarDireccion() async {
    final direccion = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => DireccionesScreen(direccion: _direccion),
      ),
    );
    if (!mounted || direccion == null) return;

    setState(() => _direccion = direccion);
    _avisar(direccion.isEmpty ? 'Dirección eliminada.' : 'Dirección guardada.');
  }

  Future<void> _elegirPago() async {
    final metodo = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => MetodosPagoScreen(metodo: _metodoPago),
      ),
    );
    if (!mounted || metodo == null) return;

    setState(() => _metodoPago = metodo);
    _avisar('Preferencia de pago guardada: $_metodoPago.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final usuario = PointZeroState.instance.usuarioActual;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Cabecera verde bosque con avatar de iniciales y engrane
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 54, 22, 36),
                  color: verdeBosque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: verdeLima,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 3,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              usuario.iniciales,
                              style: const TextStyle(
                                color: verdeBosque,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: _editarPerfil,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.settings_outlined,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        usuario.nombre,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        usuario.miembroDesde,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Tarjeta flotante con las 6 opciones
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE6EAE7)),
                    ),
                    child: Column(
                      children: [
                        _OpcionPerfil(
                          icono: Icons.receipt_long_outlined,
                          titulo: 'Mis pedidos',
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const MainScreen(initialIndex: 2),
                              ),
                            );
                          },
                        ),
                        _OpcionPerfil(
                          icono: Icons.favorite_border_rounded,
                          titulo: 'Mis favoritos',
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const MainScreen(initialIndex: 1),
                              ),
                            );
                          },
                        ),
                        _OpcionPerfil(
                          icono: Icons.my_location_rounded,
                          titulo: 'Direcciones guardadas',
                          onTap: _editarDireccion,
                        ),
                        _OpcionPerfil(
                          icono: Icons.credit_card_outlined,
                          titulo: 'Métodos de pago',
                          onTap: _elegirPago,
                        ),
                        _OpcionPerfil(
                          icono: Icons.help_outline_rounded,
                          titulo: 'Ayuda y soporte',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AyudaScreen(),
                              ),
                            );
                          },
                        ),
                        _OpcionPerfil(
                          icono: Icons.logout_rounded,
                          titulo: 'Cerrar sesión',
                          mostrarDivisor: false,
                          onTap: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AccesoScreen(),
                              ),
                              (route) => false,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Text(
                    'Tus datos se usan solo para gestionar tu cuenta y tus pedidos.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8C938F),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OpcionPerfil extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final VoidCallback onTap;
  final bool mostrarDivisor;

  const _OpcionPerfil({
    required this.icono,
    required this.titulo,
    required this.onTap,
    this.mostrarDivisor = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: const Color(0xFF145A3E), size: 20),
          ),
          title: Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: Color(0xFF151917),
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF8C938F),
          ),
        ),
        if (mostrarDivisor)
          const Divider(height: 1, indent: 68, color: Color(0xFFE6EAE7)),
      ],
    );
  }
}