import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/platillo.dart';
import '../models/point_zero_state.dart';
import 'carrito_screen.dart';
import 'detalle_platillo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);
  static const Color verdeLima = Color(0xFFC3E86D);

  final TextEditingController _busquedaController = TextEditingController();
  String _categoriaSeleccionada = 'Todo';
  String _busqueda = '';

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Widget _construirImagenCard(Platillo platillo) {
    final img = platillo.imagen?.trim();
    if (img != null && img.isNotEmpty) {
      if (img.startsWith('http://') || img.startsWith('https://')) {
        return Image.network(
          img,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Icon(platillo.icono, size: 48, color: platillo.colorIcono),
          ),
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
          errorBuilder: (_, __, ___) => Center(
            child: Icon(platillo.icono, size: 48, color: platillo.colorIcono),
          ),
        );
      } catch (_) {
        return Center(
          child: Icon(platillo.icono, size: 48, color: platillo.colorIcono),
        );
      }
    }
    return Center(
      child: Icon(platillo.icono, size: 48, color: platillo.colorIcono),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final state = PointZeroState.instance;

        final categoriasDinamicas = <String>{
          'Todo',
          ...state.platillos.map((p) => p.categoria),
        }.toList();

        if (!categoriasDinamicas.contains(_categoriaSeleccionada)) {
          _categoriaSeleccionada = 'Todo';
        }

        final filtrados = state.platillos.where((p) {
          final coincideCategoria = _categoriaSeleccionada == 'Todo' ||
              p.categoria == _categoriaSeleccionada;
          final texto = _busqueda.trim().toLowerCase();
          final coincideTexto = texto.isEmpty ||
              p.nombre.toLowerCase().contains(texto) ||
              p.restaurante.toLowerCase().contains(texto);
          return coincideCategoria && coincideTexto;
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          floatingActionButton: state.totalArticulosCarrito > 0
              ? FloatingActionButton.extended(
                  backgroundColor: verdeBosque,
                  foregroundColor: Colors.white,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CarritoScreen()),
                    );
                  },
                  icon: const Icon(Icons.shopping_bag_rounded),
                  label: Text(
                    'Ver pedido (${state.totalArticulosCarrito}) · \$${state.totalCarrito.toInt()}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : null,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                state.totalArticulosCarrito > 0 ? 90 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Barra superior con logo Point Zero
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
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE3E7E4)),
                        ),
                        child: const Icon(
                          Icons.restaurant_menu_rounded,
                          size: 20,
                          color: Color(0xFF4F5653),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Saludo dinámico con el nombre del usuario
                  Text(
                    'Hola, ${state.usuarioActual.primerNombre} 👋',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B726E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '¿Qué se te antoja\nhoy?',
                    style: TextStyle(
                      fontSize: 27,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF151917),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Buscador
                  TextField(
                    controller: _busquedaController,
                    onChanged: (valor) => setState(() => _busqueda = valor),
                    decoration: InputDecoration(
                      hintText: 'Busca platillos o restaurantes',
                      hintStyle: const TextStyle(
                        color: Color(0xFF8C938F),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF6B726E),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: Color(0xFFE3E7E4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: verdeBosque),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Filtros por categoría
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categoriasDinamicas.map((cat) {
                        final activo = _categoriaSeleccionada == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: activo,
                            selectedColor: verdeBosque,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: activo
                                  ? Colors.white
                                  : const Color(0xFF4F5653),
                              fontWeight: FontWeight.w700,
                            ),
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: activo
                                    ? verdeBosque
                                    : const Color(0xFFE3E7E4),
                              ),
                            ),
                            onSelected: (_) {
                              setState(() => _categoriaSeleccionada = cat);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Banner promocional de temporada
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A6646),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DE TEMPORADA · -15%',
                                style: TextStyle(
                                  color: verdeLima,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Fresco, rico\ny de aquí.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Conoce el menú local de hoy.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 12),
                              InkWell(
                                onTap: () {
                                  setState(
                                      () => _categoriaSeleccionada = 'Todo');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: verdeLima,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Ver menú ->',
                                    style: TextStyle(
                                      color: Color(0xFF151917),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.eco_rounded,
                            color: verdeLima,
                            size: 46,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Sección Más pedidos
                  Row(
                    children: [
                      const Text(
                        'Más pedidos',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF151917),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setState(() => _categoriaSeleccionada = 'Todo');
                        },
                        child: const Text(
                          'Ver todos',
                          style: TextStyle(
                            color: verdeBosque,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (filtrados.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No se encontraron platillos con ese filtro.',
                          style: TextStyle(color: Color(0xFF6B726E)),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtrados.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.80,
                      ),
                      itemBuilder: (context, index) {
                        final Platillo platillo = filtrados[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetallePlatilloScreen(platillo: platillo),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: const Color(0xFFE6EAE7)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: double.infinity,
                                      color: platillo.colorFondo,
                                      child: _construirImagenCard(platillo),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  platillo.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: Color(0xFF151917),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${platillo.precio.toInt()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: verdeBosque,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}