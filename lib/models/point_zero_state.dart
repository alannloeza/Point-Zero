import 'package:flutter/material.dart';
import 'pedido.dart';
import 'platillo.dart';
import 'usuario.dart';

class PointZeroState extends ChangeNotifier {
  static final PointZeroState instance = PointZeroState._internal();

  PointZeroState._internal() {
    _inicializarDatos();
  }

  Usuario usuarioActual = Usuario(
    nombre: 'Jonathan Maldonado',
    correo: 'jonathan@pointzero.mx',
  );

  final List<Platillo> platillos = [];
  final List<Restaurante> restaurantes = [];
  final List<ItemPedido> carrito = [];
  final List<Pedido> pedidos = [];

  void _inicializarDatos() {
    platillos.addAll([
      Platillo(
        id: 'p1',
        nombre: 'Bowl del huerto',
        restaurante: 'El Huerto',
        categoria: 'Comidas',
        descripcionCorta: 'Verde, crujiente y preparado al momento.',
        ingredientes:
            'Quinoa, aguacate, pepino, jitomate cherry, hojas frescas y aderezo cítrico de la casa.',
        precio: 129,
        tiempoPreparacion: '15 min',
        calificacion: 4.9,
        totalResenas: 126,
        colorFondo: const Color(0xFFF3D4BA),
        icono: Icons.rice_bowl_rounded,
        colorIcono: const Color(0xFF1A6B48),
        esFavorito: true,
        opciones: [
          OpcionExtra(nombre: 'Agrega proteína', precioExtra: 25),
          OpcionExtra(nombre: 'Aderezo aparte', precioExtra: 0),
          OpcionExtra(nombre: 'Sin cebolla morada', precioExtra: 0),
        ],
      ),
      Platillo(
        id: 'p2',
        nombre: 'Pasta cremosa',
        restaurante: 'El Huerto',
        categoria: 'Comidas',
        descripcionCorta: 'Pasta artesanal con salsa suave de hierbas.',
        ingredientes:
            'Fettuccine al dente, crema ligera de albahaca, parmesano fresco y pimienta negra.',
        precio: 165,
        tiempoPreparacion: '20 min',
        calificacion: 4.8,
        totalResenas: 94,
        colorFondo: const Color(0xFFD5E9D8),
        icono: Icons.ramen_dining_rounded,
        colorIcono: const Color(0xFFD49B2A),
        esFavorito: true,
        opciones: [
          OpcionExtra(nombre: 'Extra queso parmesano', precioExtra: 18),
          OpcionExtra(nombre: 'Pollo a la plancha', precioExtra: 30),
        ],
      ),
      Platillo(
        id: 'p3',
        nombre: 'Tacos de cochinita',
        restaurante: 'El Huerto',
        categoria: 'Desayunos',
        descripcionCorta: 'Receta tradicional yucateca con cebolla morada.',
        ingredientes:
            'Tres tortillas hechas a mano, cochinita pibil horneada lentamente y xnipec.',
        precio: 145,
        tiempoPreparacion: '18 min',
        calificacion: 4.9,
        totalResenas: 210,
        colorFondo: const Color(0xFFF3D8BA),
        icono: Icons.lunch_dining_rounded,
        colorIcono: const Color(0xFFC86428),
        esFavorito: true,
        opciones: [
          OpcionExtra(nombre: 'Salsa habanera aparte', precioExtra: 0),
          OpcionExtra(nombre: 'Orden extra de tortillas', precioExtra: 12),
        ],
      ),
      Platillo(
        id: 'p4',
        nombre: 'Limonada de la casa',
        restaurante: 'El Huerto',
        categoria: 'Bebidas',
        descripcionCorta: 'Refrescante con limón recién exprimido y menta.',
        ingredientes:
            'Jugo natural de limón verde, hojas de hierbabuena fresca y toque ligero de miel.',
        precio: 49,
        tiempoPreparacion: '5 min',
        calificacion: 4.7,
        totalResenas: 88,
        colorFondo: const Color(0xFFF3E2BA),
        icono: Icons.local_drink_rounded,
        colorIcono: const Color(0xFFE0B422),
        esFavorito: true,
        opciones: [
          OpcionExtra(nombre: 'Agua mineral', precioExtra: 8),
          OpcionExtra(nombre: 'Sin azúcar', precioExtra: 0),
        ],
      ),
    ]);

    restaurantes.addAll([
      Restaurante(
        id: 'r1',
        nombre: 'El Huerto',
        especialidad: 'Cocina fresca y bowls · Cancún',
        tiempoEntrega: '15 - 20 min',
        calificacion: 4.9,
        esFavorito: true,
      ),
      Restaurante(
        id: 'r2',
        nombre: 'La Ceiba Cocina Local',
        especialidad: 'Desayunos y antojitos regionales',
        tiempoEntrega: '20 - 25 min',
        calificacion: 4.8,
        esFavorito: true,
      ),
    ]);

    pedidos.addAll([
      Pedido(
        id: 'ord_1',
        folio: '#PZ-2048',
        restaurante: 'El Huerto',
        items: [
          ItemPedido(
            platillo: platillos[0],
            cantidad: 2,
            precioUnitarioFinal: 129,
          ),
        ],
        fechaTexto: 'Hoy',
        tiempoEstimado: 'Listo aprox. en 12 min',
        estado: EstadoPedido.preparando,
      ),
      Pedido(
        id: 'ord_2',
        folio: '#PZ-1982',
        restaurante: 'El Huerto',
        items: [
          ItemPedido(
            platillo: platillos[2],
            cantidad: 3,
            precioUnitarioFinal: 145,
          ),
        ],
        fechaTexto: 'Ayer · 2:35 pm',
        tiempoEstimado: 'Entregado',
        estado: EstadoPedido.entregado,
      ),
    ]);
  }

  void iniciarSesion({required String nombre, required String correo}) {
    usuarioActual = Usuario(
      nombre: nombre.trim().isEmpty ? 'Jonathan Maldonado' : nombre.trim(),
      correo: correo.trim().isEmpty ? 'usuario@pointzero.mx' : correo.trim(),
    );
    notifyListeners();
  }

  void toggleFavoritoPlatillo(String id) {
    final index = platillos.indexWhere((p) => p.id == id);
    if (index != -1) {
      platillos[index].esFavorito = !platillos[index].esFavorito;
      notifyListeners();
    }
  }

  void toggleFavoritoRestaurante(String id) {
    final index = restaurantes.indexWhere((r) => r.id == id);
    if (index != -1) {
      restaurantes[index].esFavorito = !restaurantes[index].esFavorito;
      notifyListeners();
    }
  }

  List<Platillo> get platillosFavoritos =>
      platillos.where((p) => p.esFavorito).toList();

  List<Restaurante> get restaurantesFavoritos =>
      restaurantes.where((r) => r.esFavorito).toList();

  int get totalArticulosCarrito =>
      carrito.fold(0, (suma, item) => suma + item.cantidad);

  double get totalCarrito =>
      carrito.fold(0.0, (suma, item) => suma + item.subtotal);

  void agregarAlCarrito(
    Platillo platillo, {
    int cantidad = 1,
    List<String> extras = const [],
    double precioUnitarioFinal = 0,
  }) {
    final precioFinal =
        precioUnitarioFinal > 0 ? precioUnitarioFinal : platillo.precio;
    carrito.add(
      ItemPedido(
        platillo: platillo,
        cantidad: cantidad,
        extrasSeleccionados: extras,
        precioUnitarioFinal: precioFinal,
      ),
    );
    notifyListeners();
  }

  void eliminarItemCarrito(int index) {
    if (index >= 0 && index < carrito.length) {
      carrito.removeAt(index);
      notifyListeners();
    }
  }

  void confirmarPedido() {
    if (carrito.isEmpty) return;
    final nuevoFolio = '#PZ-${2049 + pedidos.length}';
    final nuevoPedido = Pedido(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      folio: nuevoFolio,
      restaurante: carrito.first.platillo.restaurante,
      items: List<ItemPedido>.from(carrito),
      fechaTexto: 'Ahora',
      tiempoEstimado: 'Listo aprox. en 15 min',
      estado: EstadoPedido.confirmado,
    );
    pedidos.insert(0, nuevoPedido);
    carrito.clear();
    notifyListeners();
  }

  void avanzarEstadoPedido(String id) {
    final index = pedidos.indexWhere((p) => p.id == id);
    if (index == -1) return;
    final actual = pedidos[index].estado;
    if (actual == EstadoPedido.confirmado) {
      pedidos[index].estado = EstadoPedido.preparando;
    } else if (actual == EstadoPedido.preparando) {
      pedidos[index].estado = EstadoPedido.enCamino;
    } else if (actual == EstadoPedido.enCamino) {
      pedidos[index].estado = EstadoPedido.entregado;
    }
    notifyListeners();
  }

  void calificarPedido(String id, int estrellas) {
    final index = pedidos.indexWhere((p) => p.id == id);
    if (index != -1) {
      pedidos[index].calificacion = estrellas;
      notifyListeners();
    }
  }
}