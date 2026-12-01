import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/platillo.dart';
import '../models/point_zero_state.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);
  bool _enviando = false;

  Widget _miniaturaPlatillo(Platillo platillo) {
    final img = platillo.imagen?.trim();
    if (img != null && img.isNotEmpty) {
      if (img.startsWith('http://') || img.startsWith('https://')) {
        return Image.network(
          img,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(platillo.icono, color: platillo.colorIcono),
        );
      }
      try {
        final base64Puro = img.contains(',') ? img.split(',').last : img;
        return Image.memory(
          base64Decode(base64Puro),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(platillo.icono, color: platillo.colorIcono),
        );
      } catch (_) {
        return Icon(platillo.icono, color: platillo.colorIcono);
      }
    }
    return Icon(platillo.icono, color: platillo.colorIcono);
  }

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
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    color: item.platillo.colorFondo,
                                    child: _miniaturaPlatillo(item.platillo),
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
                                  onPressed: _enviando
                                      ? null
                                      : () => state.eliminarItemCarrito(index),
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
                                onPressed: _enviando
                                    ? null
                                    : () async {
                                        setState(() => _enviando = true);
                                        final error =
                                            await state.confirmarPedido();
                                        if (!context.mounted) return;
                                        setState(() => _enviando = false);

                                        if (error == null) {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                '¡Pedido enviado a MySQL! Ya aparece en la web y en Mis pedidos.',
                                              ),
                                              backgroundColor: verdeBosque,
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(error),
                                              backgroundColor: Colors.redAccent,
                                            ),
                                          );
                                        }
                                      },
                                child: _enviando
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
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