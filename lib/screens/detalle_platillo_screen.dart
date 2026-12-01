import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/platillo.dart';
import '../models/point_zero_state.dart';

class DetallePlatilloScreen extends StatefulWidget {
  final Platillo platillo;

  const DetallePlatilloScreen({super.key, required this.platillo});

  @override
  State<DetallePlatilloScreen> createState() => _DetallePlatilloScreenState();
}

class _DetallePlatilloScreenState extends State<DetallePlatilloScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);
  late List<OpcionExtra> _opcionesLocales;

  @override
  void initState() {
    super.initState();
    _opcionesLocales = widget.platillo.opciones.map((o) => o.copy()).toList();
  }

  double get _precioTotal {
    final extra = _opcionesLocales
        .where((o) => o.seleccionado)
        .fold(0.0, (sum, o) => sum + o.precioExtra);
    return widget.platillo.precio + extra;
  }

  Widget _iconoPorDefecto(Platillo platillo) {
    return Center(
      child: Container(
        width: 170,
        height: 170,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.35),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          platillo.icono,
          size: 86,
          color: platillo.colorIcono,
        ),
      ),
    );
  }

  Widget _construirImagenPlatillo(Platillo platillo) {
    final img = platillo.imagen?.trim();
    if (img != null && img.isNotEmpty) {
      if (img.startsWith('http://') || img.startsWith('https://')) {
        return Image.network(
          img,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _iconoPorDefecto(platillo),
        );
      }
      try {
        final base64Puro = img.contains(',') ? img.split(',').last : img;
        final bytes = base64Decode(base64Puro);
        return Image.memory(
          bytes,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _iconoPorDefecto(platillo),
        );
      } catch (_) {
        return _iconoPorDefecto(platillo);
      }
    }
    return _iconoPorDefecto(platillo);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final platillo = PointZeroState.instance.platillos.firstWhere(
          (p) => p.id == widget.platillo.id,
          orElse: () => widget.platillo,
        );

        return Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              // Cabecera con foto real o ícono y botones atrás / favorito
              Container(
                height: 270,
                width: double.infinity,
                color: platillo.colorFondo,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: _construirImagenPlatillo(platillo),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.chevron_left_rounded,
                                  color: Color(0xFF151917),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                PointZeroState.instance
                                    .toggleFavoritoPlatillo(platillo.id);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  platillo.esFavorito
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: platillo.esFavorito
                                      ? Colors.redAccent
                                      : const Color(0xFF151917),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Contenido del platillo
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${platillo.restaurante.toUpperCase()} · ${platillo.etiquetaFrescura}',
                            style: const TextStyle(
                              color: verdeBosque,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFE09F3E),
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${platillo.calificacion} (${platillo.totalResenas})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD68C28),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        platillo.nombre,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF151917),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        platillo.descripcionCorta,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B726E),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        platillo.ingredientes,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: Color(0xFF4F5653),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: const [
                          Text(
                            'Personaliza tu pedido',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF151917),
                            ),
                          ),
                          Spacer(),
                          Text(
                            'Opcional',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: verdeBosque,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._opcionesLocales.map((opcion) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                opcion.seleccionado = !opcion.seleccionado;
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: opcion.seleccionado
                                    ? const Color(0xFFF1F7F4)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: opcion.seleccionado
                                      ? verdeBosque
                                      : const Color(0xFFE3E7E4),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      opcion.precioExtra > 0
                                          ? '${opcion.nombre} (+\$${opcion.precioExtra.toInt()})'
                                          : opcion.nombre,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF151917),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    opcion.seleccionado
                                        ? Icons.check_circle_rounded
                                        : Icons.add_rounded,
                                    color: opcion.seleccionado
                                        ? verdeBosque
                                        : const Color(0xFF4F5653),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              // Botón inferior Agregar al pedido
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdeBosque,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        final extras = _opcionesLocales
                            .where((o) => o.seleccionado)
                            .map((o) => o.nombre)
                            .toList();
                        PointZeroState.instance.agregarAlCarrito(
                          platillo,
                          extras: extras,
                          precioUnitarioFinal: _precioTotal,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${platillo.nombre} agregado a tu pedido',
                            ),
                            backgroundColor: verdeBosque,
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Agregar al pedido',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            '\$${_precioTotal.toInt()}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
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
}