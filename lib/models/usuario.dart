class Usuario {
  int? id;
  String nombre;
  String correo;
  String telefono;
  String miembroDesde;

  Usuario({
    this.id,
    required this.nombre,
    required this.correo,
    this.telefono = '',
    this.miembroDesde = 'Miembro desde 2026',
  });

  String get primerNombre {
    final partes = nombre.trim().split(' ');
    return partes.isNotEmpty && partes.first.isNotEmpty
        ? partes.first
        : 'Usuario';
  }

  String get iniciales {
    final partes = nombre
        .trim()
        .split(' ')
        .where((parte) => parte.isNotEmpty)
        .toList();
    if (partes.isEmpty) return 'PZ';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
  }
}