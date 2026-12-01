import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../models/point_zero_state.dart';
import 'carrito_screen.dart';

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);
  bool _verSoloAnteriores = false;

  void _mostrarDetallePedido(BuildContext context, Pedido pedido) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Detalle ${pedido.folio}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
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
            const SizedBox(height: 6),
            Text(
              pedido.tiempoEstimado,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B726E)),
            ),
            const Divider(height: 24),
            ...pedido.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Text(
                      '${item.cantidad}x',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: verdeBosque,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.platillo.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF151917),
                        ),
                      ),
                    ),
                    Text(
                      '\$${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF151917),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  '\$${pedido.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: verdeBosque,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
            child: RefreshIndicator(
              color: verdeBosque,
              onRefresh: () => state.cargarPedidosClienteDesdeApi(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                          label: const Text('Anteriores'),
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
                    if (!_verSoloAnteriores) ...[
                      if (enCurso.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFE6EAE7)),
                          ),
                          child: const Text(
                            'No tienes pedidos en curso en este momento.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF6B726E)),
                          ),
                        )
                      else
                        ...enCurso.map(
                          (pedido) => _TarjetaPedidoEnCurso(
                            pedido: pedido,
                            onVerDetalle: () =>
                                _mostrarDetallePedido(context, pedido),
                          ),
                        ),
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
                    if (anteriores.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Aún no tienes pedidos anteriores.',
                            style: TextStyle(color: Color(0xFF6B726E)),
                          ),
                        ),
                      )
                    else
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
                ),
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
  final VoidCallback onVerDetalle;

  const _TarjetaPedidoEnCurso({
    required this.pedido,
    required this.onVerDetalle,
  });

  static const Color verdeBosque = Color(0xFF145A3E);

  @override
  Widget build(BuildContext context) {
    final primerItem = pedido.items.first;
    final totalPiezas =
        pedido.items.fold<int>(0, (sum, item) => sum + item.cantidad);
    final pasos = ['Confirmado', 'Preparando', 'Listo', 'Entregado'];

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
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: primerItem.platillo.colorFondo,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  primerItem.platillo.icono,
                  color: primerItem.platillo.colorIcono,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pedido.items.length > 1
                          ? '${primerItem.platillo.nombre} y ${pedido.items.length - 1} más · $totalPiezas'
                          : '${primerItem.platillo.nombre} · ${primerItem.cantidad}',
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
                        fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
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
                onTap: onVerDetalle,
                child: const Text(
                  'Ver detalle ->',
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
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: primerItem.platillo.colorFondo,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  primerItem.platillo.icono,
                  color: primerItem.platillo.colorIcono,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${primerItem.platillo.nombre} · ${primerItem.cantidad}',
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