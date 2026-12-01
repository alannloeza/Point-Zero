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
  int _cantidad = 1;

  @override
  void initState() {
    super.initState();
    _opcionesLocales = widget.platillo.opciones.map((o) => o.copy()).toList();
  }

  double get _precioUnitario {
    final extra = _opcionesLocales
        .where((o) => o.seleccionado)
        .fold(0.0, (sum, o) => sum + o.precioExtra);
    return widget.platillo.precio + extra;
  }

  double get _precioTotal => _precioUnitario * _cantidad;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final platillo = widget.platillo;

        return Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              // Cabecera ilustrada con botones atrás y favorito
              Container(
                height: 250,
                width: double.infinity,
                color: platillo.colorFondo,
                child: SafeArea(
                  child: Stack(
                    children: [
                      Center(
                        child: Container(
                          width: 155,
                          height: 155,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            platillo.icono,
                            size: 80,
                            color: platillo.colorIcono,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 16,
                        child: InkWell(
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
                      ),
                      Positioned(
                        top: 12,
                        right: 16,
                        child: InkWell(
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
                      ),
                    ],
                  ),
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
                      const SizedBox(height: 12),
                      Text(
                        platillo.ingredientes,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: Color(0xFF4F5653),
                        ),
                      ),
                      if (_opcionesLocales.isNotEmpty) ...[
                        const SizedBox(height: 22),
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
                      const SizedBox(height: 22),
                      // Selector destacado de cantidad
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7F6),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE3E7E4)),
                        ),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Cantidad',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF151917),
                                  ),
                                ),
                                Text(
                                  '\$${_precioUnitario.toInt()} c/u',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B726E),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF151917),
                                disabledBackgroundColor:
                                    const Color(0xFFEAECEB),
                              ),
                              onPressed: _cantidad > 1
                                  ? () => setState(() => _cantidad--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded, size: 20),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                '$_cantidad',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF151917),
                                ),
                              ),
                            ),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: verdeBosque,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => setState(() => _cantidad++),
                              icon: const Icon(Icons.add_rounded, size: 20),
                            ),
                          ],
                        ),
                      ),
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
                        elevation: 0,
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
                          cantidad: _cantidad,
                          extras: extras,
                          precioUnitarioFinal: _precioUnitario,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                '$_cantidad x ${platillo.nombre} agregado a tu pedido',
                              ),
                              backgroundColor: verdeBosque,
                            ),
                          );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _cantidad == 1
                                ? 'Agregar al pedido'
                                : 'Agregar $_cantidad al pedido',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            '\$${_precioTotal.toInt()}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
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