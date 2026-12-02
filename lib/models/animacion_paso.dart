import 'package:flutter/material.dart';

/// Una pieza de papel durante un doblez: va de [desde] a [hasta]
/// (ambas listas tienen el mismo número de puntos, en coordenadas libres).
class FormaAnim {
  final List<Offset> desde;
  final List<Offset> hasta;
  final bool reversoInicio; // ¿se ve la cara de atrás al empezar?
  final bool reversoFin; // ¿se ve la cara de atrás al terminar?

  /// Marcas (huellas de dobleces ya desdoblados). Lista plana de pares:
  /// [p0, q0, p1, q1, ...]. Ambas listas tienen el mismo largo.
  final List<Offset> marcasDesde;
  final List<Offset> marcasHasta;

  /// Eje (bisagra) alrededor del cual esta pieza gira en 3D al doblarse.
  /// Si es null, la pieza simplemente se interpola en 2D.
  final Offset? ejeA;
  final Offset? ejeB;
  final bool ejeDetras; // true = gira hacia atrás

  /// Transparencia al inicio y al final (para pasos de transformación).
  final double opacidadInicio;
  final double opacidadFin;

  /// Color fijo (figuras dibujadas a mano). Si es null se usa frente/reverso.
  final Color? color;

  const FormaAnim({
    required this.desde,
    required this.hasta,
    required this.reversoInicio,
    required this.reversoFin,
    this.marcasDesde = const [],
    this.marcasHasta = const [],
    this.ejeA,
    this.ejeB,
    this.ejeDetras = false,
    this.opacidadInicio = 1,
    this.opacidadFin = 1,
    this.color,
  });
}

/// Línea punteada del doblez + flecha que indica hacia dónde se dobla.
class GuiaPliegue {
  final Offset a;
  final Offset b;
  final Offset flechaDesde;
  final Offset flechaHasta;

  const GuiaPliegue({
    required this.a,
    required this.b,
    required this.flechaDesde,
    required this.flechaHasta,
  });
}

/// Un movimiento completo (uno o varios dobleces a la vez).
class TransicionAnim {
  final List<FormaAnim> formas;
  final List<GuiaPliegue> guias;
  final Rect cajaInicio; // para centrar y ajustar el tamaño del papel
  final Rect cajaFin;

  /// true = "doblar y desdoblar": el papel va y vuelve a su posición.
  final bool vaiven;

  const TransicionAnim({
    required this.formas,
    required this.guias,
    required this.cajaInicio,
    required this.cajaFin,
    this.vaiven = false,
  });
}

/// Animación 2D de un paso del tutorial.
class AnimacionPaso {
  final List<TransicionAnim> transiciones;
  final Color colorFrente;
  final Color colorReverso;

  const AnimacionPaso({
    required this.transiciones,
    required this.colorFrente,
    required this.colorReverso,
  });
}