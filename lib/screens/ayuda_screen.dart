import 'package:flutter/material.dart';

class AyudaScreen extends StatelessWidget {
  const AyudaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final preguntas = [
      {
        'pregunta': '¿Cómo sigo el estado de mi pedido?',
        'respuesta':
            'Entra a la pestaña Pedidos en la barra inferior para ver el progreso en tiempo real.',
      },
      {
        'pregunta': '¿Cómo aplico el 15% de temporada?',
        'respuesta':
            'Los platillos participantes en el banner principal ya incluyen el precio promocional.',
      },
      {
        'pregunta': 'Contacto directo · Point Zero Cancún',
        'respuesta': 'Correo: soporte@pointzero.mx · Horario: 8:00 am - 10:00 pm',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF151917),
        elevation: 0,
        title: const Text(
          'Ayuda y soporte',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: preguntas.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = preguntas[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6EAE7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['pregunta']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Color(0xFF151917),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item['respuesta']!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF6B726E),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}