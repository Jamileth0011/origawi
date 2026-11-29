import 'dart:math' as math;
import 'package:flutter/material.dart';

class Animacion3DOrigami extends StatefulWidget {
  final Color colorFrente;
  final Color colorReverso;
  final double tamano;

  const Animacion3DOrigami({
    super.key,
    this.colorFrente = const Color(0xFFCDDC39), // Verde lima
    this.colorReverso = const Color(0xFFF0F4C3),
    this.tamano = 200,
  });

  @override
  State<Animacion3DOrigami> createState() => _Animacion3DOrigamiState();
}

class _Animacion3DOrigamiState extends State<Animacion3DOrigami>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animacion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // Duración del doblez
    )..repeat(reverse: true); // Va y viene
    
    _animacion = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.tamano,
      height: widget.tamano,
      child: AnimatedBuilder(
        animation: _animacion,
        builder: (context, child) {
          // El ángulo va de 0 a 180 grados (pi radianes)
          final angulo = _animacion.value * math.pi;
          
          // Calculamos la sombra dependiendo de qué tanto se ha doblado
          final sombraIntensidad = (math.sin(angulo) * 0.5) + 0.2;

          return Stack(
            alignment: Alignment.center,
            children: [
              // 1. La base del papel (parte fija)
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002) // Perspectiva 3D
                  ..rotateX(0.4), // Inclinación base
                child: Container(
                  width: widget.tamano * 0.7,
                  height: widget.tamano * 0.7,
                  decoration: BoxDecoration(
                    color: widget.colorReverso,
                    border: Border.all(color: Colors.black26, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: sombraIntensidad),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                ),
              ),
              
              // 2. La solapa que se dobla
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002)
                  ..rotateX(0.4)
                  ..rotateX(angulo), // El doblez dinámico
                child: Container(
                  width: widget.tamano * 0.7,
                  height: widget.tamano * 0.35,
                  decoration: BoxDecoration(
                    // Cambia de color cuando se voltea
                    color: angulo > math.pi / 2 
                        ? widget.colorFrente 
                        : widget.colorReverso,
                    border: Border.all(color: Colors.black26, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: sombraIntensidad * 0.8),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}