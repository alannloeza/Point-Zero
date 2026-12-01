import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/platillo.dart';
import '../models/point_zero_state.dart';
import 'detalle_platillo_screen.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  static const Color verdeBosque = Color(0xFF145A3E);

  bool _verRestaurantes = false;
  bool _mostrarBuscador = false;
  String _filtroBusqueda = '';
  final TextEditingController _busquedaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    PointZeroState.instance.cargarFavoritosClienteDesdeApi();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  Widget _miniaturaFavorito(Platillo platillo) {
    final img = platillo.imagen?.trim();
    if (img != null && img.isNotEmpty) {
      if (img.startsWith('http://') || img.startsWith('https://')) {
        return Image.network(
          img,
          width: 58,
          height: 58,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(platillo.icono, color: platillo.colorIcono, size: 30),
        );
      }
      try {
        final base64Puro = img.contains(',') ? img.split(',').last : img;
        return Image.memory(
          base64Decode(base64Puro),
          width: 58,
          height: 58,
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PointZeroState.instance,
      builder: (context, _) {
        final state = PointZeroState.instance;
        final query = _filtroBusqueda.trim().toLowerCase();

        final platillosFav = state.platillosFavoritos.where((p) {
          if (query.isEmpty) return true;
          return p.nombre.toLowerCase().contains(query) ||
              p.restaurante.toLowerCase().contains(query);
        }).toList();

        final restaurantesFav = state.restaurantesFavoritos.where((r) {
          if (query.isEmpty) return true;
          return r.nombre.toLowerCase().contains(query) ||
              r.especialidad.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'TUS GUARDADOS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: Color(0xFF8C938F),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Favoritos',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF151917),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tus antojos de siempre, a un toque.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B726E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _mostrarBuscador = !_mostrarBuscador;
                            if (!_mostrarBuscador) {
                              _filtroBusqueda = '';
                              _busquedaCtrl.clear();
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE3E7E4)),
                          ),
                          child: Icon(
                            _mostrarBuscador
                                ? Icons.close_rounded
                                : Icons.search_rounded,
                            color: const Color(0xFF151917),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_mostrarBuscador) ...[
                    const SizedBox(height: 14),
                    TextField(
                      controller: _busquedaCtrl,
                      autofocus: true,
                      onChanged: (valor) =>
                          setState(() => _filtroBusqueda = valor),
                      decoration: InputDecoration(
                        hintText: 'Filtrar en tus favoritos...',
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
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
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
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ChoiceChip(
                        label: Text(
                            'Platillos ${state.platillosFavoritos.length}'),
                        selected: !_verRestaurantes,
                        selectedColor: verdeBosque,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: !_verRestaurantes
                              ? Colors.white
                              : const Color(0xFF4F5653),
                          fontWeight: FontWeight.w700,
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: !_verRestaurantes
                                ? verdeBosque
                                : const Color(0xFFE3E7E4),
                          ),
                        ),
                        onSelected: (_) {
                          setState(() => _verRestaurantes = false);
                        },
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: Text(
                          'Restaurantes ${state.restaurantesFavoritos.length}',
                        ),
                        selected: _verRestaurantes,
                        selectedColor: verdeBosque,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _verRestaurantes
                              ? Colors.white
                              : const Color(0xFF4F5653),
                          fontWeight: FontWeight.w700,
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: _verRestaurantes
                                ? verdeBosque
                                : const Color(0xFFE3E7E4),
                          ),
                        ),
                        onSelected: (_) {
                          setState(() => _verRestaurantes = true);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (!_verRestaurantes)
                    platillosFav.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text(
                                'No tienes platillos guardados aún.',
                                style: TextStyle(color: Color(0xFF6B726E)),
                              ),
                            ),
                          )
                        : Column(
                            children: platillosFav.map((platillo) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFE6EAE7),
                                    ),
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetallePlatilloScreen(
                                          platillo: platillo,
                                        ),
                                      ),
                                    );
                                  },
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 58,
                                      height: 58,
                                      color: platillo.colorFondo,
                                      child: _miniaturaFavorito(platillo),
                                    ),
                                  ),
                                  title: Text(
                                    platillo.nombre,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      color: Color(0xFF151917),
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(
                                        '${platillo.restaurante} · ${platillo.tiempoPreparacion}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF8C938F),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${platillo.precio.toInt()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: verdeBosque,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Quitar de favoritos',
                                    onPressed: () => state
                                        .toggleFavoritoPlatillo(platillo.id),
                                    icon: const Icon(
                                      Icons.favorite_rounded,
                                      color: Color(0xFFD92D20),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          )
                  else
                    restaurantesFav.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text(
                                'No tienes restaurantes guardados aún.',
                                style: TextStyle(color: Color(0xFF6B726E)),
                              ),
                            ),
                          )
                        : Column(
                            children: restaurantesFav.map((rest) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFE6EAE7),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6F2EC),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.storefront_rounded,
                                        color: verdeBosque,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            rest.nombre,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16,
                                              color: Color(0xFF151917),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${rest.especialidad} · ${rest.tiempoEntrega}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF6B726E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Quitar de favoritos',
                                      onPressed: () =>
                                          state.toggleFavoritoRestaurante(
                                        rest.id,
                                      ),
                                      icon: const Icon(
                                        Icons.favorite_rounded,
                                        color: Color(0xFFD92D20),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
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