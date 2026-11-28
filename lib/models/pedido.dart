import 'platillo.dart';

enum EstadoPedido {
  confirmado,
  preparando,
  enCamino,
  entregado,
}

class ItemPedido {
  final Platillo platillo;
  int cantidad;
  final List<String> extrasSeleccionados;
  final double precioUnitarioFinal;

  ItemPedido({
    required this.platillo,
    this.cantidad = 1,
    this.extrasSeleccionados = const [],
    required this.precioUnitarioFinal,
  });

  double get subtotal => precioUnitarioFinal * cantidad;
}

class Pedido {
  final String id;
  final String folio;
  final String restaurante;
  final List<ItemPedido> items;
  final String fechaTexto;
  final String tiempoEstimado;
  EstadoPedido estado;
  int calificacion;

  Pedido({
    required this.id,
    required this.folio,
    required this.restaurante,
    required this.items,
    required this.fechaTexto,
    required this.tiempoEstimado,
    required this.estado,
    this.calificacion = 0,
  });

  double get total => items.fold(0.0, (suma, item) => suma + item.subtotal);

  bool get estaEnCurso => estado != EstadoPedido.entregado;

  String get etiquetaEstado {
    switch (estado) {
      case EstadoPedido.confirmado:
        return 'Confirmado';
      case EstadoPedido.preparando:
        return 'Preparando';
      case EstadoPedido.enCamino:
        return 'En camino';
      case EstadoPedido.entregado:
        return 'Entregado';
    }
  }

  int get indicePaso {
    switch (estado) {
      case EstadoPedido.confirmado:
        return 0;
      case EstadoPedido.preparando:
        return 1;
      case EstadoPedido.enCamino:
        return 2;
      case EstadoPedido.entregado:
        return 3;
    }
  }
}