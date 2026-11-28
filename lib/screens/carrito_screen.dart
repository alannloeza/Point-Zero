import 'package:flutter/material.dart';
import '../models/point_zero_state.dart';

class CarritoScreen extends StatelessWidget {
  const CarritoScreen({super.key});

  static const Color verdeBosque = Color(0xFF145A3E);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final state = PointZeroState.instance;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF151917),
            elevation: 0,
            title: const Text(
              'Tu pedido actual',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: state.carrito.isEmpty
              ? const Center(
                  child: Text(
                    'Aún no agregas platillos a tu pedido.',
                    style: TextStyle(color: Color(0xFF6B726E), fontSize: 15),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: state.carrito.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = state.carrito[index];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: const Color(0xFFE6EAE7)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: item.platillo.colorFondo,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    item.platillo.icono,
                                    color: item.platillo.colorIcono,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.platillo.nombre} x${item.cantidad}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      if (item.extrasSeleccionados.isNotEmpty)
                                        Text(
                                          item.extrasSeleccionados.join(', '),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B726E),
                                          ),
                                        ),
                                      Text(
                                        '\$${item.subtotal.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: verdeBosque,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      state.eliminarItemCarrito(index),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Color(0xFFE6EAE7)),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Total a pagar',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '\$${state.totalCarrito.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: verdeBosque,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: verdeBosque,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () {
                                  state.confirmarPedido();
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        '¡Pedido confirmado! Puedes seguirlo en Mis pedidos.',
                                      ),
                                      backgroundColor: verdeBosque,
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Confirmar pedido',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}