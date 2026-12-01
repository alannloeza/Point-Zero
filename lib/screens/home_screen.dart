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

  final List<String> _categorias = ['Todo', 'Desayunos', 'Comidas', 'Bebidas'];

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final state = PointZeroState.instance;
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
                      children: _categorias.map((cat) {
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
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {
                        final Platillo platillo = filtrados[index];
                        final cantidadEnCarrito = state.carrito
                            .where((i) => i.platillo.id == platillo.id)
                            .fold<int>(0, (sum, i) => sum + i.cantidad);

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
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: platillo.colorFondo,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      platillo.icono,
                                      size: 46,
                                      color: platillo.colorIcono,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  platillo.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: Color(0xFF151917),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      '\$${platillo.precio.toInt()}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        color: verdeBosque,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (cantidadEnCarrito == 0)
                                      InkWell(
                                        onTap: () {
                                          state.agregarAlCarrito(
                                            platillo,
                                            cantidad: 1,
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: verdeBosque,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Text(
                                            '+ Agregar',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F7F4),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: verdeBosque,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                final idx = state.carrito
                                                    .lastIndexWhere(
                                                  (i) =>
                                                      i.platillo.id ==
                                                      platillo.id,
                                                );
                                                if (idx != -1) {
                                                  state.cambiarCantidadCarrito(
                                                    idx,
                                                    -1,
                                                  );
                                                }
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 4,
                                                ),
                                                child: Icon(
                                                  Icons.remove_rounded,
                                                  size: 15,
                                                  color: verdeBosque,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '$cantidadEnCarrito',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                                color: verdeBosque,
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                state.agregarAlCarrito(
                                                  platillo,
                                                  cantidad: 1,
                                                );
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 4,
                                                ),
                                                child: Icon(
                                                  Icons.add_rounded,
                                                  size: 15,
                                                  color: verdeBosque,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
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