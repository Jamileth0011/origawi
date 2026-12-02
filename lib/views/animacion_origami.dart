import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/animacion_paso.dart';

/// Reproduce en bucle la animación 2D de un paso:
/// pausa mostrando el pliegue punteado -> el papel se dobla -> pausa final.
class AnimacionOrigami extends StatefulWidget {
  final AnimacionPaso animacion;
  final double tamano;

  const AnimacionOrigami({
    super.key,
    required this.animacion,
    this.tamano = 180,
  });

  @override
  State<AnimacionOrigami> createState() => _AnimacionOrigamiState();
}

class _AnimacionOrigamiState extends State<AnimacionOrigami>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador;

  Duration _duracion() => Duration(
        milliseconds: 1800 + widget.animacion.transiciones.length * 1500,
      );

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(vsync: this, duration: _duracion())
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant AnimacionOrigami oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animacion != widget.animacion) {
      _controlador.duration = _duracion();
      _controlador.value = 0;
      _controlador.repeat();
    }
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.tamano,
      height: widget.tamano,
      child: AnimatedBuilder(
        animation: _controlador,
        builder: (context, _) => CustomPaint(
          painter: _PintorOrigami(widget.animacion, _controlador.value),
        ),
      ),
    );
  }
}

class _PintorOrigami extends CustomPainter {
  final AnimacionPaso anim;
  final double valor; // 0..1 dentro del bucle

  _PintorOrigami(this.anim, this.valor);

  static const Color _borde = Color(0xAA1A2E1A);

  double _escala(Rect r) => 0.74 / math.max(math.max(r.width, r.height), 1e-6);

  // Gira un punto alrededor de la bisagra de la pieza (ángulo = pi * e) y le
  // aplica perspectiva: así el doblez se ve en 3D.
  Offset _punto(FormaAnim f, Offset ini, Offset fin, double e, double cx, double cy) {
    final a = f.ejeA;
    final b = f.ejeB;
    if (a == null || b == null) return Offset.lerp(ini, fin, e)!;
    final ux = b.dx - a.dx;
    final uy = b.dy - a.dy;
    final l = math.sqrt(ux * ux + uy * uy);
    if (l < 1e-9) return Offset.lerp(ini, fin, e)!;
    final tx = ux / l;
    final ty = uy / l;
    final vx = ini.dx - a.dx;
    final vy = ini.dy - a.dy;
    final along = vx * tx + vy * ty;
    final px = vx - along * tx;
    final py = vy - along * ty;
    final ang = math.pi * e;
    final x = a.dx + along * tx + px * math.cos(ang);
    final y = a.dy + along * ty + py * math.cos(ang);
    final r = math.sqrt(px * px + py * py);
    final z = (f.ejeDetras ? -1.0 : 1.0) * r * math.sin(ang);
    final pf = 700 / (700 - z);
    return Offset(cx + (x - cx) * pf, cy + (y - cy) * pf);
  }

  void _lineaDiscontinua(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total < 1) return;
    final dir = (b - a) / total;
    double d = 0;
    while (d < total) {
      final fin = math.min(d + 6, total);
      canvas.drawLine(a + dir * d, a + dir * fin, paint);
      d += 11;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = anim.transiciones.length;
    if (n == 0) return;

    // 12% pausa inicial, 76% doblando, 12% pausa final
    final u = math.min(1.0, math.max(0.0, (valor - 0.12) / 0.76));
    int idx = (u * n).floor();
    double local = u * n - idx;
    if (idx >= n) {
      idx = n - 1;
      local = 1.0;
    }
    // vaivén = "doblar y desdoblar": va hasta el doblez y regresa
    final double base;
    if (anim.transiciones[idx].vaiven) {
      base = (local < 0.5 ? local * 2 : (1 - local) * 2);
    } else {
      base = local;
    }
    final e = Curves.easeInOut.transform(base);

    // Centrado y tamaño: se interpolan para que el papel siempre quepa
    final escIni = _escala(anim.transiciones[idx].cajaInicio);
    final escFin = _escala(anim.transiciones[idx].cajaFin);
    final sc = escIni + (escFin - escIni) * e;
    final cx = anim.transiciones[idx].cajaInicio.center.dx +
        (anim.transiciones[idx].cajaFin.center.dx - anim.transiciones[idx].cajaInicio.center.dx) * e;
    final cy = anim.transiciones[idx].cajaInicio.center.dy +
        (anim.transiciones[idx].cajaFin.center.dy - anim.transiciones[idx].cajaInicio.center.dy) * e;

    Offset aPantalla(Offset p) => Offset(
          ((p.dx - cx) * sc + 0.5) * size.width,
          ((p.dy - cy) * sc + 0.5) * size.height,
        );

    final relleno = Paint()..style = PaintingStyle.fill;
    final contorno = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round
      ..color = _borde;

    final marca = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _borde.withValues(alpha: 0.4);

    for (final f in anim.transiciones[idx].formas) {
      final op = f.opacidadInicio + (f.opacidadFin - f.opacidadInicio) * e;
      if (op <= 0.01) continue;
      final path = Path();
      for (var i = 0; i < f.desde.length; i++) {
        final p = aPantalla(_punto(f, f.desde[i], f.hasta[i], e, cx, cy));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      final reverso = e >= 0.5 ? f.reversoFin : f.reversoInicio;
      final colorBase =
          f.color ?? (reverso ? anim.colorReverso : anim.colorFrente);
      // La pieza que gira se oscurece un poco al levantarse (sensación de luz)
      final elevacion = f.ejeA == null ? 0.0 : math.sin(math.pi * e);
      relleno.color = Color.lerp(colorBase, Colors.black, 0.22 * elevacion)!
          .withValues(alpha: op);
      contorno.color = _borde.withValues(alpha: 0.67 * op);
      canvas.drawPath(path, relleno);
      canvas.drawPath(path, contorno);

      // Marcas de dobleces ya desdoblados
      for (var i = 0; i + 1 < f.marcasDesde.length; i += 2) {
        final p = aPantalla(
            _punto(f, f.marcasDesde[i], f.marcasHasta[i], e, cx, cy));
        final q = aPantalla(
            _punto(f, f.marcasDesde[i + 1], f.marcasHasta[i + 1], e, cx, cy));
        canvas.drawLine(p, q, marca);
      }
    }

    // Línea punteada del doblez + flecha (se desvanecen al empezar a doblar)
    final alfa = math.max(0.0, 1 - e * 3);
    if (alfa > 0) {
      final trazo = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF1A2E1A).withValues(alpha: alfa);
      for (final g in anim.transiciones[idx].guias) {
        _lineaDiscontinua(canvas, aPantalla(g.a), aPantalla(g.b), trazo);

        final desde = aPantalla(g.flechaDesde);
        final hasta = aPantalla(g.flechaHasta);
        final v = hasta - desde;
        if (v.distance > 14) {
          canvas.drawLine(desde, hasta, trazo);
          final ang = math.atan2(v.dy, v.dx);
          for (final s in [-0.5, 0.5]) {
            canvas.drawLine(
              hasta,
              hasta - Offset(math.cos(ang + s), math.sin(ang + s)) * 8,
              trazo,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorOrigami old) =>
      old.valor != valor || old.anim != anim;
}