import 'package:flutter/material.dart';

class OpcionExtra {
  final String nombre;
  final double precioExtra;
  bool seleccionado;

  OpcionExtra({
    required this.nombre,
    this.precioExtra = 0.0,
    this.seleccionado = false,
  });

  OpcionExtra copy() => OpcionExtra(
        nombre: nombre,
        precioExtra: precioExtra,
        seleccionado: seleccionado,
      );
}

class Platillo {
  final String id;
  final String nombre;
  final String restaurante;
  final String categoria;
  final String etiquetaFrescura;
  final String descripcionCorta;
  final String ingredientes;
  final double precio;
  final String tiempoPreparacion;
  final double calificacion;
  final int totalResenas;
  final Color colorFondo;
  final IconData icono;
  final Color colorIcono;
  final String? imagen;
  bool esFavorito;
  final List<OpcionExtra> opciones;

  Platillo({
    required this.id,
    required this.nombre,
    required this.restaurante,
    required this.categoria,
    this.etiquetaFrescura = 'FRESCO',
    required this.descripcionCorta,
    required this.ingredientes,
    required this.precio,
    required this.tiempoPreparacion,
    required this.calificacion,
    required this.totalResenas,
    required this.colorFondo,
    required this.icono,
    required this.colorIcono,
    this.imagen,
    this.esFavorito = false,
    List<OpcionExtra>? opciones,
  }) : opciones = opciones ?? [];
}

class Restaurante {
  final String id;
  final String nombre;
  final String especialidad;
  final String tiempoEntrega;
  final double calificacion;
  bool esFavorito;

  Restaurante({
    required this.id,
    required this.nombre,
    required this.especialidad,
    required this.tiempoEntrega,
    required this.calificacion,
    this.esFavorito = false,
  });
}