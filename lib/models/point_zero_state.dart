import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'pedido.dart';
import 'platillo.dart';
import 'usuario.dart';

class PointZeroState extends ChangeNotifier {
  static final PointZeroState instance = PointZeroState._internal();

  // Si corres Flutter en Windows o Chrome deja 'http://localhost:3000/api'
  // Si usas emulador de Android cámbialo a 'http://10.0.2.2:3000/api'
  static const String baseUrl = 'http://localhost:3000/api';

  PointZeroState._internal() {
    _inicializarDatos();
    cargarPlatillosDesdeApi();
    Timer.periodic(const Duration(seconds: 5), (_) {
      cargarPlatillosDesdeApi();
      cargarPedidosClienteDesdeApi();
    });
  }

  int? idClienteActual;

  bool get estaAutenticado => idClienteActual != null;

  Usuario usuarioActual = Usuario(
    nombre: 'Invitado',
    correo: '',
  );

  final List<Platillo> platillos = [];
  final List<Restaurante> restaurantes = [];
  final List<ItemPedido> carrito = [];
  final List<Pedido> pedidos = [];
  final Set<String> _favoritosIds = {};

  Future<void> cargarSesionGuardada() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('cliente_id');
    final nombre = prefs.getString('cliente_nombre');
    final correo = prefs.getString('cliente_correo');
    final telefono = prefs.getString('cliente_telefono') ?? '';

    if (id != null && nombre != null && correo != null) {
      idClienteActual = id;
      usuarioActual = Usuario(
        id: id,
        nombre: nombre,
        correo: correo,
        telefono: telefono,
      );
      await Future.wait([
        cargarPedidosClienteDesdeApi(),
        cargarFavoritosClienteDesdeApi(),
      ]);
      notifyListeners();
    }
  }

  Future<void> _guardarSesionLocal() async {
    final prefs = await SharedPreferences.getInstance();
    if (idClienteActual != null) {
      await prefs.setInt('cliente_id', idClienteActual!);
      await prefs.setString('cliente_nombre', usuarioActual.nombre);
      await prefs.setString('cliente_correo', usuarioActual.correo);
      await prefs.setString('cliente_telefono', usuarioActual.telefono);
    }
  }

  Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cliente_id');
    await prefs.remove('cliente_nombre');
    await prefs.remove('cliente_correo');
    await prefs.remove('cliente_telefono');
    idClienteActual = null;
    usuarioActual = Usuario(nombre: 'Invitado', correo: '');
    carrito.clear();
    pedidos.clear();
    _favoritosIds.clear();
    for (final p in platillos) {
      p.esFavorito = false;
    }
    notifyListeners();
  }

  Future<void> cargarPlatillosDesdeApi() async {
    try {
      final respuesta = await http.get(Uri.parse('$baseUrl/productos'));

      if (respuesta.statusCode == 200) {
        final List<dynamic> datos = jsonDecode(respuesta.body);

        platillos.clear();
        for (final item in datos) {
          final idStr = item['id'].toString();
          final categoria = (item['categoria'] ?? 'Platillos').toString();
          platillos.add(
            Platillo(
              id: idStr,
              nombre: item['nombre'] ?? 'Platillo',
              restaurante: 'Point Zero',
              categoria: categoria,
              descripcionCorta: 'Preparado al momento en Point Zero.',
              ingredientes: 'Ingredientes frescos de la casa.',
              precio: double.tryParse(item['precio'].toString()) ?? 0.0,
              tiempoPreparacion: '15 min',
              calificacion: 4.8,
              totalResenas: 50,
              colorFondo: const Color(0xFFF3D4BA),
              icono: _iconoPorCategoria(categoria),
              colorIcono: const Color(0xFF1A6B48),
              imagen: item['imagen']?.toString(),
              esFavorito: _favoritosIds.contains(idStr),
            ),
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error cargando platillos: $e');
    }
  }

  Future<void> cargarFavoritosClienteDesdeApi() async {
    final idCliente = idClienteActual;
    if (idCliente == null) return;

    try {
      final respuesta =
          await http.get(Uri.parse('$baseUrl/clientes/$idCliente/favoritos'));
      if (respuesta.statusCode == 200) {
        final List<dynamic> ids = jsonDecode(respuesta.body);
        _favoritosIds
          ..clear()
          ..addAll(ids.map((e) => e.toString()));

        for (final p in platillos) {
          p.esFavorito = _favoritosIds.contains(p.id);
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error cargando favoritos: $e');
    }
  }

  Future<void> cargarPedidosClienteDesdeApi() async {
    final idCliente = idClienteActual;
    if (idCliente == null) return;

    try {
      final respuesta =
          await http.get(Uri.parse('$baseUrl/clientes/$idCliente/pedidos'));

      if (respuesta.statusCode == 200) {
        final List<dynamic> datos = jsonDecode(respuesta.body);
        final calificacionesPrevias = {
          for (final p in pedidos) p.id: p.calificacion,
        };

        final nuevosPedidos = <Pedido>[];

        for (final c in datos) {
          final idStr = c['id'].toString();
          final estado = _mapearEstadoComanda((c['estado'] ?? '').toString());
          final itemsJson = (c['items'] as List<dynamic>?) ?? [];

          final itemsPedido = itemsJson.map((it) {
            final prodId = it['id_producto'].toString();
            final categoria = (it['categoria'] ?? 'Platillos').toString();
            final precioUnit =
                double.tryParse(it['precio_unitario'].toString()) ?? 0.0;
            final cantidad = int.tryParse(it['cantidad'].toString()) ?? 1;

            final existente = platillos.where((p) => p.id == prodId).toList();
            final platillo = existente.isNotEmpty
                ? existente.first
                : Platillo(
                    id: prodId,
                    nombre: it['nombre'] ?? 'Platillo',
                    restaurante: 'Point Zero',
                    categoria: categoria,
                    descripcionCorta: 'Preparado al momento en Point Zero.',
                    ingredientes: 'Ingredientes frescos de la casa.',
                    precio: precioUnit,
                    tiempoPreparacion: '15 min',
                    calificacion: 4.8,
                    totalResenas: 50,
                    colorFondo: const Color(0xFFF3D4BA),
                    icono: _iconoPorCategoria(categoria),
                    colorIcono: const Color(0xFF1A6B48),
                    imagen: it['imagen']?.toString(),
                  );

            return ItemPedido(
              platillo: platillo,
              cantidad: cantidad,
              precioUnitarioFinal: precioUnit,
            );
          }).toList();

          if (itemsPedido.isEmpty) continue;

          nuevosPedidos.add(
            Pedido(
              id: idStr,
              folio: '#PZ-$idStr',
              restaurante: 'Point Zero',
              items: itemsPedido,
              fechaTexto: '${c['fecha'] ?? ''} · ${c['hora'] ?? ''}'.trim(),
              tiempoEstimado: estado == EstadoPedido.entregado
                  ? 'Entregado'
                  : 'Listo aprox. en 15 min',
              estado: estado,
              calificacion: calificacionesPrevias[idStr] ?? 0,
            ),
          );
        }

        pedidos
          ..clear()
          ..addAll(nuevosPedidos);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error cargando historial de pedidos: $e');
    }
  }

  EstadoPedido _mapearEstadoComanda(String estadoSql) {
    switch (estadoSql) {
      case 'en_cocina':
        return EstadoPedido.preparando;
      case 'lista':
        return EstadoPedido.enCamino;
      case 'entregada':
      case 'por_cobrar':
      case 'pagada':
        return EstadoPedido.entregado;
      default:
        return EstadoPedido.confirmado;
    }
  }

  IconData _iconoPorCategoria(String categoria) {
    final cat = categoria.toLowerCase();
    if (cat.contains('bebida')) return Icons.local_drink_rounded;
    if (cat.contains('postre')) return Icons.icecream_rounded;
    return Icons.restaurant_rounded;
  }

  void _inicializarDatos() {
    restaurantes.addAll([
      Restaurante(
        id: 'r1',
        nombre: 'Point Zero',
        especialidad: 'Cocina fresca y antojitos · Cancún',
        tiempoEntrega: '15 - 20 min',
        calificacion: 4.9,
        esFavorito: true,
      ),
    ]);
  }

  Future<String?> registrarEnApi({
    required String nombre,
    required String correo,
    required String contrasena,
    required String telefono,
  }) async {
    try {
      final respuesta = await http.post(
        Uri.parse('$baseUrl/clientes/registro'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre': nombre.trim(),
          'correo': correo.trim(),
          'contrasena': contrasena.trim(),
          'telefono': telefono.trim(),
        }),
      );

      final data = jsonDecode(respuesta.body);
      if (respuesta.statusCode == 201) {
        final id = int.tryParse(data['id'].toString());
        idClienteActual = id;
        usuarioActual = Usuario(
          id: id,
          nombre: data['nombre'] ?? nombre.trim(),
          correo: data['correo'] ?? correo.trim(),
          telefono: data['telefono'] ?? telefono.trim(),
        );
        await _guardarSesionLocal();
        await Future.wait([
          cargarPedidosClienteDesdeApi(),
          cargarFavoritosClienteDesdeApi(),
        ]);
        notifyListeners();
        return null;
      }
      return data['error']?.toString() ?? 'No se pudo crear la cuenta.';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  Future<String?> loginEnApi({
    required String correo,
    required String contrasena,
  }) async {
    try {
      final respuesta = await http.post(
        Uri.parse('$baseUrl/clientes/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correo': correo.trim(),
          'contrasena': contrasena.trim(),
        }),
      );

      final data = jsonDecode(respuesta.body);
      if (respuesta.statusCode == 200) {
        final id = int.tryParse(data['id'].toString());
        idClienteActual = id;
        usuarioActual = Usuario(
          id: id,
          nombre: data['nombre'] ?? 'Cliente',
          correo: data['correo'] ?? correo.trim(),
          telefono: data['telefono'] ?? '',
        );
        await _guardarSesionLocal();
        await Future.wait([
          cargarPedidosClienteDesdeApi(),
          cargarFavoritosClienteDesdeApi(),
        ]);
        notifyListeners();
        return null;
      }
      return data['error']?.toString() ?? 'Credenciales incorrectas.';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  Future<String?> actualizarPerfilEnApi({
    required String nombre,
    required String correo,
    required String telefono,
  }) async {
    final id = idClienteActual;
    if (id == null) {
      usuarioActual.nombre = nombre;
      usuarioActual.correo = correo;
      usuarioActual.telefono = telefono;
      notifyListeners();
      return null;
    }

    try {
      final respuesta = await http.put(
        Uri.parse('$baseUrl/clientes/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre': nombre.trim(),
          'correo': correo.trim(),
          'telefono': telefono.trim(),
        }),
      );

      final data = jsonDecode(respuesta.body);
      if (respuesta.statusCode == 200) {
        usuarioActual.nombre = data['nombre'] ?? nombre;
        usuarioActual.correo = data['correo'] ?? correo;
        usuarioActual.telefono = data['telefono'] ?? telefono;
        await _guardarSesionLocal();
        notifyListeners();
        return null;
      }
      return data['error']?.toString() ?? 'No se pudo actualizar el perfil.';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  void iniciarSesion({required String nombre, required String correo}) {
    usuarioActual = Usuario(
      id: idClienteActual,
      nombre: nombre.trim().isEmpty ? 'Cliente' : nombre.trim(),
      correo: correo.trim().isEmpty ? 'usuario@pointzero.mx' : correo.trim(),
    );
    notifyListeners();
  }

  Future<void> toggleFavoritoPlatillo(String id) async {
    final index = platillos.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final nuevoEstado = !platillos[index].esFavorito;
    platillos[index].esFavorito = nuevoEstado;
    if (nuevoEstado) {
      _favoritosIds.add(id);
    } else {
      _favoritosIds.remove(id);
    }
    notifyListeners();

    final idCliente = idClienteActual;
    final idProd = int.tryParse(id);
    if (idCliente != null && idProd != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/clientes/$idCliente/favoritos'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id_producto': idProd}),
        );
      } catch (e) {
        debugPrint('Error guardando favorito en MySQL: $e');
      }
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

    final extrasOrdenados = List<String>.from(extras)..sort();
    final indexExistente = carrito.indexWhere((item) {
      if (item.platillo.id != platillo.id) return false;
      final itemExtras = List<String>.from(item.extrasSeleccionados)..sort();
      if (itemExtras.length != extrasOrdenados.length) return false;
      for (int i = 0; i < itemExtras.length; i++) {
        if (itemExtras[i] != extrasOrdenados[i]) return false;
      }
      return true;
    });

    if (indexExistente != -1) {
      carrito[indexExistente].cantidad += cantidad;
    } else {
      carrito.add(
        ItemPedido(
          platillo: platillo,
          cantidad: cantidad,
          extrasSeleccionados: extras,
          precioUnitarioFinal: precioFinal,
        ),
      );
    }
    notifyListeners();
  }

  void cambiarCantidadCarrito(int index, int delta) {
    if (index < 0 || index >= carrito.length) return;
    final nuevaCantidad = carrito[index].cantidad + delta;
    if (nuevaCantidad <= 0) {
      carrito.removeAt(index);
    } else {
      carrito[index].cantidad = nuevaCantidad;
    }
    notifyListeners();
  }

  void eliminarItemCarrito(int index) {
    if (index >= 0 && index < carrito.length) {
      carrito.removeAt(index);
      notifyListeners();
    }
  }

  Future<String?> confirmarPedido() async {
    if (carrito.isEmpty) return 'Tu carrito está vacío.';

    final itemsPayload = carrito.map((item) {
      return {
        'id_producto': int.tryParse(item.platillo.id) ?? 0,
        'cantidad': item.cantidad,
      };
    }).toList();

    try {
      final respuesta = await http.post(
        Uri.parse('$baseUrl/comandas'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'origen': 'app',
          'num_mesa': 1,
          'id_cliente': idClienteActual,
          'items': itemsPayload,
        }),
      );

      if (respuesta.statusCode == 201) {
        carrito.clear();
        await cargarPedidosClienteDesdeApi();
        notifyListeners();
        return null;
      } else {
        final err = jsonDecode(respuesta.body);
        return err['error']?.toString() ?? 'No se pudo enviar el pedido.';
      }
    } catch (e) {
      return 'Error de conexión con el servidor: $e';
    }
  }

  Future<void> avanzarEstadoPedido(String id) async {
    final index = pedidos.indexWhere((p) => p.id == id);
    if (index == -1) return;
    final actual = pedidos[index].estado;

    String? nuevoEstadoSql;
    if (actual == EstadoPedido.confirmado) {
      pedidos[index].estado = EstadoPedido.preparando;
      nuevoEstadoSql = 'en_cocina';
    } else if (actual == EstadoPedido.preparando) {
      pedidos[index].estado = EstadoPedido.enCamino;
      nuevoEstadoSql = 'lista';
    } else if (actual == EstadoPedido.enCamino) {
      pedidos[index].estado = EstadoPedido.entregado;
      nuevoEstadoSql = 'entregada';
    }
    notifyListeners();

    if (nuevoEstadoSql != null) {
      try {
        await http.patch(
          Uri.parse('$baseUrl/comandas/$id/estado'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'estado': nuevoEstadoSql}),
        );
      } catch (e) {
        debugPrint('Error actualizando estado en servidor: $e');
      }
    }
  }

  void calificarPedido(String id, int estrellas) {
    final index = pedidos.indexWhere((p) => p.id == id);
    if (index != -1) {
      pedidos[index].calificacion = estrellas;
      notifyListeners();
    }
  }
}