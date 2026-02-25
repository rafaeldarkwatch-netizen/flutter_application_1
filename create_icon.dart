import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';

void main() async {
  // Criar um ícone simples para o HC Hamburgueria
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  
  // Fundo preto
  final paint = Paint()..color = Colors.black;
  canvas.drawRect(const Rect.fromLTWH(0, 0, 256, 256), paint);
  
  // Hambúrguer estilizado
  final burgerPaint = Paint()..color = Colors.white;
  
  // Pão superior
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(50, 40, 156, 40), const Radius.circular(20)),
    burgerPaint,
  );
  
  // Carne
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(50, 85, 156, 30), const Radius.circular(10)),
    burgerPaint,
  );
  
  // Queijo
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(50, 120, 156, 15), const Radius.circular(5)),
    burgerPaint,
  );
  
  // Alface
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(50, 140, 156, 20), const Radius.circular(8)),
    burgerPaint,
  );
  
  // Pão inferior
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(50, 165, 156, 40), const Radius.circular(20)),
    burgerPaint,
  );
  
  // Texto "HC" embaixo
  final textPainter = TextPainter(
    text: const TextSpan(
      text: 'HC',
      style: TextStyle(
        color: Colors.white,
        fontSize: 48,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: TextDirection.ltr,
  );
  textPainter.layout();
  textPainter.paint(canvas, const Offset(90, 210));
  
  // Salvar como imagem
  final picture = recorder.endRecording();
  final img = await picture.toImage(256, 256);
  final pngBytes = await img.toByteData(format: ui.ImageByteFormat.png);
  
  final file = File('hc_hamburgueria_icon.png');
  await file.writeAsBytes(pngBytes!.buffer.asUint8List());
  
  print('Ícone criado: hc_hamburgueria_icon.png');
}
