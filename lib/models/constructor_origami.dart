import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'animacion_paso.dart';
import 'origawi.dart';

/// Una pieza dibujada a mano para un paso de transformación
/// (aplastar, pliegue inverso, inflar, ensamblar...).
class FormaNueva {
  final List<Offset> pts;
  final bool reverso; // true = se pinta con el color del reverso
  final Color? color; // color fijo opcional (ojos, pico, tallo...)

  const FormaNueva(this.pts, {this.reverso = false, this.color});
}

/// Describe un doblez: la recta [a]-[b] es el pliegue y [lado] es un punto
/// que está del lado del papel que SE MUEVE.
/// - [capas]: si se indica, solo se doblan las N capas (polígonos) de arriba.
///   Si además [detras] es true, se doblan las N capas de ABAJO.
/// - [detras]: la parte doblada pasa por detrás en vez de por delante.
/// - [marca]: "doblar y desdoblar": se anima el doblez, el papel vuelve a su
///   sitio y queda una línea de marca.
/// - [Pliegue.voltear]: da la vuelta al papel (como pasar la hoja).
class Pliegue {
  final Offset a;
  final Offset b;
  final Offset lado;
  final int? capas;
  final bool detras;
  final bool marca;
  final bool voltear;

  /// Si no es null, este "doblez" es una transformación: el papel actual se
  /// desvanece y aparecen estas piezas (pasos que no son dobleces planos).
  final List<FormaNueva>? reemplazo;

  const Pliegue(
    this.a,
    this.b, {
    required this.lado,
    this.capas,
    this.detras = false,
    this.marca = false,
  })  : voltear = false,
        reemplazo = null;

  const Pliegue.voltear()
      : a = Offset.zero,
        b = Offset.zero,
        lado = Offset.zero,
        capas = null,
        detras = false,
        marca = false,
        voltear = true,
        reemplazo = null;

  const Pliegue.reemplazar(List<FormaNueva> formas)
      : a = Offset.zero,
        b = Offset.zero,
        lado = Offset.zero,
        capas = null,
        detras = false,
        marca = false,
        voltear = false,
        reemplazo = formas;

  /// Lleva cada vértice al [centro] (cuatro dobleces simultáneos).
  static List<Pliegue> esquinasAlCentro(List<Offset> vertices, Offset centro) {
    return vertices.map((v) {
      final m = Offset((v.dx + centro.dx) / 2, (v.dy + centro.dy) / 2);
      final dx = centro.dx - v.dx;
      final dy = centro.dy - v.dy;
      return Pliegue(
        Offset(m.dx - dy, m.dy + dx),
        Offset(m.dx + dy, m.dy - dx),
        lado: v,
      );
    }).toList();
  }
}

class _Marca {
  Offset p;
  Offset q;
  Offset p0;
  Offset q0;
  _Marca(this.p, this.q, this.p0, this.q0);
}

class _Forma {
  List<Offset> pts;
  List<Offset> ini;
  bool rev;
  bool rev0;
  final List<_Marca> marcas;
  Offset? ejeA; // bisagra del último doblez que movió esta pieza
  Offset? ejeB;
  bool ejeDetras = false;
  Color? color;

  _Forma(this.pts, this.ini, this.rev, this.rev0, [List<_Marca>? marcas])
      : marcas = marcas ?? [];

  void copiarEje(_Forma o) {
    ejeA = o.ejeA;
    ejeB = o.ejeB;
    ejeDetras = o.ejeDetras;
    color = o.color;
  }
}

List<_Forma> _clonar(List<_Forma> e) => e
    .map((f) => _Forma(
          List<Offset>.from(f.pts),
          List<Offset>.from(f.ini),
          f.rev,
          f.rev0,
          f.marcas.map((m) => _Marca(m.p, m.q, m.p0, m.q0)).toList(),
        )..copiarEje(f))
    .toList();

double _cruz(Offset a, Offset b, Offset p) {
  return (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
}

double _area(List<Offset> pts) {
  double suma = 0;
  for (var i = 0; i < pts.length; i++) {
    final p = pts[i];
    final q = pts[(i + 1) % pts.length];
    suma += p.dx * q.dy - q.dx * p.dy;
  }
  return suma.abs() / 2;
}

Offset _reflejar(Offset p, Offset a, Offset b) {
  final dx = b.dx - a.dx;
  final dy = b.dy - a.dy;
  final l = dx * dx + dy * dy;
  final t = ((p.dx - a.dx) * dx + (p.dy - a.dy) * dy) / l;
  final fx = a.dx + t * dx;
  final fy = a.dy + t * dy;
  return Offset(2 * fx - p.dx, 2 * fy - p.dy);
}

Offset _espejo(Offset p) => Offset(-p.dx, p.dy);

/// Recorta una marca con el semiplano signo*cruz >= 0.
_Marca? _recortarMarca(_Marca m, Offset a, Offset b, double signo) {
  final dp = signo * _cruz(a, b, m.p);
  final dq = signo * _cruz(a, b, m.q);
  if (dp >= -1e-9 && dq >= -1e-9) return _Marca(m.p, m.q, m.p0, m.q0);
  if (dp <= 1e-9 && dq <= 1e-9) return null;
  final t = dp / (dp - dq);
  final x = Offset.lerp(m.p, m.q, t)!;
  final x0 = Offset.lerp(m.p0, m.q0, t)!;
  if (dp > 0) return _Marca(m.p, x, m.p0, x0);
  return _Marca(x, m.q, x0, m.q0);
}

/// Se queda con la parte del polígono donde signo*cruz >= 0.
_Forma? _recortar(_Forma f, Offset a, Offset b, double signo) {
  final pts = <Offset>[];
  final ini = <Offset>[];
  final n = f.pts.length;
  for (var k = 0; k < n; k++) {
    final p = f.pts[k];
    final q = f.pts[(k + 1) % n];
    final pi = f.ini[k];
    final qi = f.ini[(k + 1) % n];
    final dp = signo * _cruz(a, b, p);
    final dq = signo * _cruz(a, b, q);
    if (dp >= -1e-9) {
      pts.add(p);
      ini.add(pi);
    }
    if ((dp > 1e-9 && dq < -1e-9) || (dp < -1e-9 && dq > 1e-9)) {
      final l = dp / (dp - dq);
      pts.add(Offset.lerp(p, q, l)!);
      ini.add(Offset.lerp(pi, qi, l)!);
    }
  }
  if (pts.length < 3 || _area(pts) < 1e-5) return null;
  final marcas = <_Marca>[];
  for (final m in f.marcas) {
    final r = _recortarMarca(m, a, b, signo);
    if (r != null) marcas.add(r);
  }
  return _Forma(pts, ini, f.rev, f.rev0, marcas)..copiarEje(f);
}

/// Tramo de la recta a-b que cae dentro del polígono (para las marcas).
_Marca? _segmentoEnPoligono(Offset a, Offset b, List<Offset> pts) {
  final xs = <Offset>[];
  for (var k = 0; k < pts.length; k++) {
    final p = pts[k];
    final q = pts[(k + 1) % pts.length];
    final dp = _cruz(a, b, p);
    final dq = _cruz(a, b, q);
    if ((dp > 1e-9 && dq < -1e-9) || (dp < -1e-9 && dq > 1e-9)) {
      xs.add(Offset.lerp(p, q, dp / (dp - dq))!);
    } else if (dp.abs() <= 1e-9) {
      xs.add(p);
    }
  }
  if (xs.length < 2) return null;
  final dir = b - a;
  Offset menor = xs.first;
  Offset mayor = xs.first;
  double dMenor = double.infinity;
  double dMayor = -double.infinity;
  for (final p in xs) {
    final d = p.dx * dir.dx + p.dy * dir.dy;
    if (d < dMenor) {
      dMenor = d;
      menor = p;
    }
    if (d > dMayor) {
      dMayor = d;
      mayor = p;
    }
  }
  if ((mayor - menor).distance < 1e-3) return null;
  return _Marca(menor, mayor, menor, mayor);
}

Offset _promedio(List<Offset> puntos) {
  double x = 0;
  double y = 0;
  for (final p in puntos) {
    x += p.dx;
    y += p.dy;
  }
  return Offset(x / puntos.length, y / puntos.length);
}

List<_Forma> _plegar(List<_Forma> estado, Pliegue f, List<GuiaPliegue> guias) {
  // Transformación: el papel se sustituye por piezas dibujadas a mano.
  if (f.reemplazo != null) {
    return f.reemplazo!
        .map((n) => _Forma(
              List<Offset>.from(n.pts),
              List<Offset>.from(n.pts),
              n.reverso,
              n.reverso,
            )..color = n.color)
        .toList();
  }

  // Voltear: espejo respecto al eje vertical y se invierte el orden de capas.
  if (f.voltear) {
    return estado.reversed
        .map((s) => _Forma(
              s.pts.map(_espejo).toList(),
              s.ini,
              !s.rev,
              s.rev0,
              s.marcas
                  .map((m) => _Marca(_espejo(m.p), _espejo(m.q), m.p0, m.q0))
                  .toList(),
            )
              ..ejeA = const Offset(0, -100)
              ..ejeB = const Offset(0, 100)
              ..ejeDetras = false
              ..color = s.color)
        .toList();
  }

  final signo = _cruz(f.a, f.b, f.lado) > 0 ? 1.0 : -1.0;

  final candidatos = <int>[];
  for (var i = 0; i < estado.length; i++) {
    if (_recortar(estado[i], f.a, f.b, signo) != null) candidatos.add(i);
  }
  final elegidos = <int>{};
  if (f.capas == null) {
    elegidos.addAll(candidatos);
  } else {
    final n = math.min(f.capas!, candidatos.length);
    if (f.detras) {
      elegidos.addAll(candidatos.sublist(0, n));
    } else {
      elegidos.addAll(candidatos.sublist(candidatos.length - n));
    }
  }

  final quedan = <_Forma>[];
  final mueven = <_Forma>[];
  final enLinea = <Offset>[];
  final antes = <Offset>[];
  final despues = <Offset>[];

  for (var i = 0; i < estado.length; i++) {
    if (elegidos.contains(i)) {
      final st = _recortar(estado[i], f.a, f.b, -signo);
      final mv = _recortar(estado[i], f.a, f.b, signo);
      if (st != null) quedan.add(st);
      if (mv != null) {
        for (final p in mv.pts) {
          if (_cruz(f.a, f.b, p).abs() < 1e-6) enLinea.add(p);
        }
        final nuevos = mv.pts.map((p) => _reflejar(p, f.a, f.b)).toList();
        antes.addAll(mv.pts);
        despues.addAll(nuevos);
        mueven.add(_Forma(
          nuevos,
          mv.ini,
          !mv.rev,
          mv.rev0,
          mv.marcas
              .map((m) => _Marca(
                    _reflejar(m.p, f.a, f.b),
                    _reflejar(m.q, f.a, f.b),
                    m.p0,
                    m.q0,
                  ))
              .toList(),
        )
          ..ejeA = f.a
          ..ejeB = f.b
          ..ejeDetras = f.detras
          ..color = mv.color);
      }
    } else {
      quedan.add(estado[i]);
    }
  }

  if (enLinea.length >= 2 && antes.isNotEmpty) {
    final dir = f.b - f.a;
    Offset menor = enLinea.first;
    Offset mayor = enLinea.first;
    double dMenor = double.infinity;
    double dMayor = -double.infinity;
    for (final p in enLinea) {
      final d = p.dx * dir.dx + p.dy * dir.dy;
      if (d < dMenor) {
        dMenor = d;
        menor = p;
      }
      if (d > dMayor) {
        dMayor = d;
        mayor = p;
      }
    }
    guias.add(GuiaPliegue(
      a: menor,
      b: mayor,
      flechaDesde: _promedio(antes),
      flechaHasta: _promedio(despues),
    ));
  }

  final alReves = mueven.reversed.toList();
  return f.detras ? [...alReves, ...quedan] : [...quedan, ...alReves];
}

Rect _caja(List<Offset> puntos) {
  double minX = puntos.first.dx;
  double maxX = puntos.first.dx;
  double minY = puntos.first.dy;
  double maxY = puntos.first.dy;
  for (final p in puntos) {
    minX = math.min(minX, p.dx);
    maxX = math.max(maxX, p.dx);
    minY = math.min(minY, p.dy);
    maxY = math.max(maxY, p.dy);
  }
  return Rect.fromLTRB(minX, minY, maxX, maxY);
}

/// Va doblando una hoja paso a paso y genera la animación de cada paso.
/// El estado del papel de un paso es el punto de partida del siguiente.
class ConstructorOrigami {
  final Color colorFrente;
  final Color colorReverso;
  List<_Forma> _estado;

  ConstructorOrigami({
    required List<Offset> hoja,
    required this.colorFrente,
    required this.colorReverso,
  }) : _estado = [
          _Forma(List<Offset>.from(hoja), List<Offset>.from(hoja), false, false),
        ];

  PasoOrigami _armar(
    int numero,
    String descripcion,
    List<TransicionAnim> transiciones,
    String? piezas,
  ) {
    return PasoOrigami(
      numeroPaso: numero,
      descripcion: descripcion,
      recursoAnimacion: 'assets/image/logo_gato_blanco.png',
      piezasRequeridas: piezas,
      animacion: AnimacionPaso(
        transiciones: transiciones,
        colorFrente: colorFrente,
        colorReverso: colorReverso,
      ),
    );
  }

  List<Offset> _aplanar(List<_Marca> ms, bool inicio) => [
        for (final m in ms) ...[inicio ? m.p0 : m.p, inicio ? m.q0 : m.q],
      ];

  /// [pliegues]: lista de movimientos; cada movimiento es una lista de
  /// dobleces que ocurren a la vez (deben tocar zonas distintas del papel).
  /// Un movimiento con `marca: true` es "doblar y desdoblar".
  PasoOrigami paso({
    required int numero,
    required String descripcion,
    required List<List<Pliegue>> pliegues,
    String? piezas,
  }) {
    final transiciones = <TransicionAnim>[];

    for (final simultaneos in pliegues) {
      final esMarca = simultaneos.any((p) => p.marca);
      final respaldo = esMarca ? _clonar(_estado) : null;
      final esReemplazo = simultaneos.any((p) => p.reemplazo != null);
      final viejas = esReemplazo ? _clonar(_estado) : null;

      for (final f in _estado) {
        f.ini = List<Offset>.from(f.pts);
        f.rev0 = f.rev;
        f.ejeA = null;
        f.ejeB = null;
        for (final m in f.marcas) {
          m.p0 = m.p;
          m.q0 = m.q;
        }
      }
      final guias = <GuiaPliegue>[];
      for (final p in simultaneos) {
        _estado = _plegar(_estado, p, guias);
      }

      if (esReemplazo) {
        // Las piezas viejas se desvanecen y las nuevas aparecen.
        final formasR = <FormaAnim>[
          for (final f in viejas!)
            FormaAnim(
              desde: List<Offset>.from(f.pts),
              hasta: List<Offset>.from(f.pts),
              reversoInicio: f.rev,
              reversoFin: f.rev,
              opacidadInicio: 1,
              opacidadFin: 0,
              color: f.color,
            ),
          for (final f in _estado)
            FormaAnim(
              desde: List<Offset>.from(f.pts),
              hasta: List<Offset>.from(f.pts),
              reversoInicio: f.rev,
              reversoFin: f.rev,
              opacidadInicio: 0,
              opacidadFin: 1,
              color: f.color,
            ),
        ];
        transiciones.add(TransicionAnim(
          formas: formasR,
          guias: const [],
          cajaInicio: _caja(<Offset>[for (final f in viejas) ...f.pts]),
          cajaFin: _caja(<Offset>[for (final f in _estado) ...f.pts]),
        ));
        continue;
      }

      final formas = _estado
          .map((f) => FormaAnim(
                desde: List<Offset>.from(f.ini),
                hasta: List<Offset>.from(f.pts),
                reversoInicio: f.rev0,
                reversoFin: f.rev,
                marcasDesde: _aplanar(f.marcas, true),
                marcasHasta: _aplanar(f.marcas, false),
                ejeA: f.ejeA,
                ejeB: f.ejeB,
                ejeDetras: f.ejeDetras,
                color: f.color,
              ))
          .toList();
      final todosIni = <Offset>[for (final f in _estado) ...f.ini];
      final todosFin = <Offset>[for (final f in _estado) ...f.pts];

      transiciones.add(TransicionAnim(
        formas: formas,
        guias: guias,
        cajaInicio: _caja(todosIni),
        cajaFin: _caja(todosFin),
        vaiven: esMarca,
      ));

      if (esMarca) {
        // El papel vuelve a su sitio, pero queda la marca del doblez.
        _estado = respaldo!;
        for (final p in simultaneos) {
          for (final f in _estado) {
            final m = _segmentoEnPoligono(p.a, p.b, f.pts);
            if (m != null) f.marcas.add(m);
          }
        }
      }
    }

    return _armar(numero, descripcion, transiciones, piezas);
  }

  /// Paso final: muestra el papel tal como quedó, sin movimiento.
  PasoOrigami pasoFinal({
    required int numero,
    required String descripcion,
    String? piezas,
  }) {
    for (final f in _estado) {
      f.ini = List<Offset>.from(f.pts);
      f.rev0 = f.rev;
      for (final m in f.marcas) {
        m.p0 = m.p;
        m.q0 = m.q;
      }
    }
    final formas = _estado
        .map((f) => FormaAnim(
              desde: List<Offset>.from(f.pts),
              hasta: List<Offset>.from(f.pts),
              reversoInicio: f.rev,
              reversoFin: f.rev,
              marcasDesde: _aplanar(f.marcas, false),
              marcasHasta: _aplanar(f.marcas, false),
              color: f.color,
            ))
        .toList();
    final caja = _caja(<Offset>[for (final f in _estado) ...f.pts]);
    return _armar(
      numero,
      descripcion,
      [
        TransicionAnim(
          formas: formas,
          guias: const [],
          cajaInicio: caja,
          cajaFin: caja,
        ),
      ],
      piezas,
    );
  }
}