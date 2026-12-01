import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../models/platillo.dart';
import '../models/point_zero_state.dart';
import 'carrito_screen.dart';

Widget _miniaturaPedido(Platillo platillo) {
  final img = platillo.imagen?.trim();
  if (img != null && img.isNotEmpty) {
    if (img.startsWith('http://') || img.startsWith('https://')) {
      return Image.network(
        img,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Icon(platillo.icono, color: platillo.colorIcono, size: 30),
      );
    }
    try {
      final base64Puro = img.contains(',') ? img.split(',').last : img;
      return Image.memory(
        base64Decode(base64Puro),
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Icon(platillo.icono, color: platillo.colorIcono, size: 30),
      );
    } catch (_) {
      return Icon(platillo.icono, color: platillo.colorIcono, size: 30);
    }
  }
  return Icon(platillo.icono, color: platillo.colorIcono, size: 30);
}

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);
  bool _verSoloAnteriores = false;

  @override
  void initState() {
    super.initState();
    PointZeroState.instance.cargarPedidosClienteDesdeApi();
  }

  void _mostrarCalificacion(BuildContext context, Pedido pedido) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Calificar ${pedido.folio}'),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (index) {
            final estrellas = index + 1;
            return IconButton(
              onPressed: () {
                PointZeroState.instance.calificarPedido(pedido.id, estrellas);
                Navigator.pop(ctx);
              },
              icon: Icon(
                estrellas <= pedido.calificacion
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: const Color(0xFFE09F3E),
                size: 32,
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final state = PointZeroState.instance;
        final enCurso = state.pedidos.where((p) => p.estaEnCurso).toList();
        final anteriores = state.pedidos.where((p) => !p.estaEnCurso).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'TU HISTORIAL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: Color(0xFF8C938F),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Mis pedidos',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF151917),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (state.totalArticulosCarrito > 0)
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CarritoScreen(),
                              ),
                            );
                          },
                          icon: Badge(
                            label: Text('${state.totalArticulosCarrito}'),
                            child: const Icon(Icons.shopping_bag_outlined),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ChoiceChip(
                        label: Text('En curso ${enCurso.length}'),
                        selected: !_verSoloAnteriores,
                        selectedColor: verdeBosque,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: !_verSoloAnteriores
                              ? Colors.white
                              : const Color(0xFF4F5653),
                          fontWeight: FontWeight.w700,
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: !_verSoloAnteriores
                                ? verdeBosque
                                : const Color(0xFFE3E7E4),
                          ),
                        ),
                        onSelected: (_) {
                          setState(() => _verSoloAnteriores = false);
                        },
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: Text('Anteriores (${anteriores.length})'),
                        selected: _verSoloAnteriores,
                        selectedColor: verdeBosque,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _verSoloAnteriores
                              ? Colors.white
                              : const Color(0xFF4F5653),
                          fontWeight: FontWeight.w700,
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: _verSoloAnteriores
                                ? verdeBosque
                                : const Color(0xFFE3E7E4),
                          ),
                        ),
                        onSelected: (_) {
                          setState(() => _verSoloAnteriores = true);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (state.pedidos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          'Todavía no tienes pedidos registrados con tu cuenta.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6B726E),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    if (!_verSoloAnteriores) ...[
                      if (enCurso.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: Text(
                            'No tienes pedidos en curso ahora mismo.',
                            style: TextStyle(color: Color(0xFF6B726E)),
                          ),
                        )
                      else
                        ...enCurso.map((pedido) => _TarjetaPedidoEnCurso(
                              pedido: pedido,
                              onAvanzar: () =>
                                  state.avanzarEstadoPedido(pedido.id),
                            )),
                      if (anteriores.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text(
                              'Pedido anterior',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF151917),
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                setState(() => _verSoloAnteriores = true);
                              },
                              child: const Text(
                                'Ver historial',
                                style: TextStyle(
                                  color: verdeBosque,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                    ...anteriores.map(
                      (pedido) => _TarjetaPedidoAnterior(
                        pedido: pedido,
                        onPedirDeNuevo: () {
                          for (final item in pedido.items) {
                            state.agregarAlCarrito(
                              item.platillo,
                              cantidad: item.cantidad,
                              precioUnitarioFinal: item.precioUnitarioFinal,
                            );
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CarritoScreen(),
                            ),
                          );
                        },
                        onCalificar: () =>
                            _mostrarCalificacion(context, pedido),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TarjetaPedidoEnCurso extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback onAvanzar;

  const _TarjetaPedidoEnCurso({
    required this.pedido,
    required this.onAvanzar,
  });

  static const Color verdeBosque = Color(0xFF145A3E);

  @override
  Widget build(BuildContext context) {
    final primerItem = pedido.items.first;
    final pasos = ['Confirmado', 'Preparando', 'En camino', 'Entregado'];
    final extraItems =
        pedido.items.length > 1 ? ' (+${pedido.items.length - 1} más)' : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6EAE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Pedido ${pedido.folio}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF151917),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAECD2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  pedido.etiquetaEstado,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC87D20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 56,
                  height: 56,
                  color: primerItem.platillo.colorFondo,
                  child: _miniaturaPedido(primerItem.platillo),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${primerItem.platillo.nombre} · ${primerItem.cantidad}$extraItems',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF151917),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pedido.restaurante} · \$${pedido.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B726E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(pasos.length, (index) {
              final activo = index <= pedido.indicePaso;
              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (index > 0)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: activo
                                  ? verdeBosque
                                  : const Color(0xFFDCE2DE),
                            ),
                          ),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: activo ? verdeBosque : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: activo
                                  ? verdeBosque
                                  : const Color(0xFFCBD2CE),
                              width: 2,
                            ),
                          ),
                        ),
                        if (index < pasos.length - 1)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: index < pedido.indicePaso
                                  ? verdeBosque
                                  : const Color(0xFFDCE2DE),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pasos[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            activo ? FontWeight.w700 : FontWeight.w500,
                        color: activo
                            ? const Color(0xFF151917)
                            : const Color(0xFF8C938F),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text(
                pedido.tiempoEstimado,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B726E),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onAvanzar,
                child: const Text(
                  'Avanzar estado ->',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: verdeBosque,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TarjetaPedidoAnterior extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback onPedirDeNuevo;
  final VoidCallback onCalificar;

  const _TarjetaPedidoAnterior({
    required this.pedido,
    required this.onPedirDeNuevo,
    required this.onCalificar,
  });

  static const Color verdeBosque = Color(0xFF145A3E);

  @override
  Widget build(BuildContext context) {
    final primerItem = pedido.items.first;
    final extraItems =
        pedido.items.length > 1 ? ' (+${pedido.items.length - 1} más)' : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6EAE7)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Pedido ${pedido.folio}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF151917),
                ),
              ),
              const Spacer(),
              Text(
                pedido.fechaTexto,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8C938F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 56,
                  height: 56,
                  color: primerItem.platillo.colorFondo,
                  child: _miniaturaPedido(primerItem.platillo),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${primerItem.platillo.nombre} · ${primerItem.cantidad}$extraItems',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF151917),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pedido.restaurante} · \$${pedido.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B726E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              InkWell(
                onTap: onPedirDeNuevo,
                child: const Text(
                  'Pedir de nuevo',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: verdeBosque,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onCalificar,
                child: Text(
                  pedido.calificacion > 0
                      ? 'Calificado (${pedido.calificacion} ★)'
                      : 'Calificar ☆',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4F5653),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}