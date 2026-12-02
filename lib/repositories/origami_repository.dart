import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/constructor_origami.dart';
import '../models/origawi.dart';

/// Coordenadas: x hacia la derecha, y hacia ABAJO. El papel está centrado en (0,0).
/// Cada `c.paso(...)` es un paso del tutorial; cada lista interna de `pliegues`
/// es un movimiento (varios dobleces a la vez) y se anima en orden.
class OrigamiRepository {
  static const List<Offset> _rombo = [
    Offset(0, -140),
    Offset(140, 0),
    Offset(0, 140),
    Offset(-140, 0),
  ];

  // ---------------- AVIÓN (7 figuras del diagrama -> 6 pasos) ----------------
  List<PasoOrigami> _pasosAvion() {
    const w = 80.0; // medio ancho de la hoja
    const h = 110.0; // medio alto de la hoja
    final c = ConstructorOrigami(
      hoja: const [Offset(-w, -h), Offset(w, -h), Offset(w, h), Offset(-w, h)],
      colorFrente: const Color(0xFFEF5B3C),
      colorReverso: const Color(0xFFFFE3DA),
    );
    // Dobleces que llevan un borde inclinado hasta la línea central
    final yBisectriz = -h + w / math.tan(math.pi / 8);
    final xAla = 2 * h * math.tan(math.pi / 16);

    return [
      c.paso(
        numero: 1,
        descripcion:
            'Dobla el papel por la mitad a lo largo y vuelve a abrirlo: solo queda la marca del centro.',
        pliegues: [
          [
            const Pliegue(Offset(0, -h), Offset(0, h),
                lado: Offset(-w / 2, 0), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Lleva las dos puntas de arriba hacia la línea del centro, como un techo de casa.',
        pliegues: [
          [
            const Pliegue(Offset(0, -h), Offset(-w, -h + w),
                lado: Offset(-w, -h)),
            const Pliegue(Offset(0, -h), Offset(w, -h + w),
                lado: Offset(w, -h)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Repite: lleva los bordes inclinados hacia la línea del centro.',
        pliegues: [
          [
            Pliegue(const Offset(0, -h), Offset(-w, yBisectriz),
                lado: const Offset(-w, -h)),
            Pliegue(const Offset(0, -h), Offset(w, yBisectriz),
                lado: const Offset(w, -h)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion: 'Dobla por la mitad hacia atrás (pliegue de montaña).',
        pliegues: [
          [
            const Pliegue(Offset(0, -h), Offset(0, h),
                lado: Offset(-w / 2, 0), detras: true),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Baja un ala hasta el borde del cuerpo y repite con la otra ala.',
        pliegues: [
          [
            // 4 capas = las piezas de cada mitad (verificado en simulación)
            Pliegue(const Offset(0, -h), Offset(xAla, h),
                lado: const Offset(w, 0), capas: 4),
          ],
          [
            Pliegue(const Offset(0, -h), Offset(xAla, h),
                lado: const Offset(w, 0), capas: 4, detras: true),
          ],
        ],
      ),
      c.pasoFinal(
        numero: 6,
        descripcion: '¡Listo! Decora tu avión, abre las alas y a volar.',
      ),
    ];
  }

  // ---------------- BALLENA (6 pasos) ----------------
  List<PasoOrigami> _pasosBallena() {
    const d = 120.0; // media diagonal del rombo
    final c = ConstructorOrigami(
      hoja: const [Offset(-d, 0), Offset(0, -d), Offset(d, 0), Offset(0, d)],
      colorFrente: const Color(0xFFE6E9F8),
      colorReverso: const Color(0xFF4C5FBF),
    );
    const k = 0.41421356 * d; // x donde los bordes tocan la línea central
    const pArriba = Offset(k, -d + k);
    const pAbajo = Offset(k, d - k);
    const xCola = 0.73 * d;

    return [
      c.paso(
        numero: 1,
        descripcion:
            'Con el papel en forma de rombo, dobla por la mitad horizontal y desdobla.',
        pliegues: [
          [
            const Pliegue(Offset(-d, 0), Offset(d, 0),
                lado: Offset(0, -d / 2), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Lleva los dos bordes de la izquierda hacia la línea del centro.',
        pliegues: [
          [
            const Pliegue(Offset(-d, 0), pArriba, lado: Offset(0, -d)),
            const Pliegue(Offset(-d, 0), pAbajo, lado: Offset(0, d)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion: 'Dobla la punta derecha hacia la izquierda.',
        pliegues: [
          [
            const Pliegue(Offset(xCola, -d), Offset(xCola, d),
                lado: Offset(d, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion: 'Dobla toda la figura por la mitad, llevando la parte de abajo hacia arriba.',
        pliegues: [
          [
            const Pliegue(Offset(-d, 0), Offset(d, 0), lado: Offset(0, d)),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Levanta la punta de la izquierda para formar la cola y baja la esquina de arriba para la cabeza.',
        pliegues: [
          [
            const Pliegue(Offset(-0.5 * d, 0), Offset(-0.2 * d, 0.3 * d),
                lado: Offset(-d, 0)),
          ],
          [
            const Pliegue(Offset(0.25 * d, -0.58 * d), Offset(0.75 * d, -0.30 * d),
                lado: Offset(k, -d + k)),
          ],
        ],
      ),
      c.paso(
        numero: 6,
        descripcion:
            '¡Tu ballena está lista! Dibújale un ojo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, 84.7), Offset(127.7, 22.6), Offset(191.3, 22.6), Offset(240, 61.2), Offset(240, 119.5), Offset(61.2, 119.5)], color: Color(0xFF4C5FBF)),
              FormaNueva([Offset(0, 3.1), Offset(32.6, 68.4), Offset(0, 84.7)], color: Color(0xFF3A4A9F)),
              FormaNueva([Offset(199, 61.2), Offset(196.7, 66.9), Offset(191, 69.2), Offset(185.4, 66.9), Offset(183, 61.2), Offset(185.4, 55.5), Offset(191, 53.2), Offset(196.7, 55.5)], color: Color(0xFF141428)),
            ]),
          ],
        ],
      ),

    ];
  }

  // ---------------- BARCO (pasos 1-6 del diagrama: base de sombrero) ----------------
  List<PasoOrigami> _pasosBarco() {
    const w = 70.0; // media anchura (A4 en vertical: 140 x 200)
    const h = 100.0;
    final c = ConstructorOrigami(
      hoja: const [Offset(-w, -h), Offset(w, -h), Offset(w, h), Offset(-w, h)],
      colorFrente: const Color(0xFF4A90E2),
      colorReverso: const Color(0xFFD9DEE4),
    );

    List<Pliegue> esquinasAtras() => const [
          Pliegue(Offset(-40, 40), Offset(-w, 70),
              lado: Offset(-w, 40), detras: true),
          Pliegue(Offset(40, 40), Offset(w, 70),
              lado: Offset(w, 40), detras: true),
        ];

    return [
      c.paso(
        numero: 1,
        descripcion: 'Toma una hoja tamaño carta o A4 y dóblala por la mitad de arriba hacia abajo.',
        pliegues: [
          [const Pliegue(Offset(-w, 0), Offset(w, 0), lado: Offset(0, -50))],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion: 'Dobla por la mitad y desdobla para marcar el centro.',
        pliegues: [
          [
            const Pliegue(Offset(0, 0), Offset(0, 100),
                lado: Offset(-w / 2, 50), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion: 'Dobla las dos esquinas de arriba hacia el centro.',
        pliegues: [
          [
            const Pliegue(Offset(0, 0), Offset(-w, 70), lado: Offset(-w, 0)),
            const Pliegue(Offset(0, 0), Offset(w, 70), lado: Offset(w, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion: 'Dobla hacia arriba la parte rectangular (solo la capa de adelante).',
        pliegues: [
          [
            const Pliegue(Offset(-w, 70), Offset(w, 70),
                lado: Offset(0, 100), capas: 1),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion: 'Dobla las esquinas hacia atrás y da la vuelta al papel.',
        pliegues: [
          esquinasAtras(),
          [const Pliegue.voltear()],
        ],
      ),
      c.paso(
        numero: 6,
        descripcion: 'Repite los pasos 4 y 5 por este lado.',
        pliegues: [
          [
            const Pliegue(Offset(-w, 70), Offset(w, 70),
                lado: Offset(0, 100), capas: 1),
          ],
          esquinasAtras(),
        ],
      ),
      c.paso(
        numero: 7,
        descripcion:
            'Abre el gorro por la mitad y aplástalo formando un rombo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -70), Offset(70, 0), Offset(-70, 0)], reverso: true),
              FormaNueva([Offset(-70, 0), Offset(70, 0), Offset(0, 70)]),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 8,
        descripcion:
            'Dobla hacia arriba un triángulo inferior y repite por detrás.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-70, 40), Offset(70, 40), Offset(0, -60)]),
              FormaNueva([Offset(-35, 40), Offset(35, 40), Offset(0, -20)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 9,
        descripcion:
            'Abre de nuevo empujando hacia afuera.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-90, 0), Offset(90, 0), Offset(60, 50), Offset(-60, 50)]),
              FormaNueva([Offset(0, -60), Offset(30, 0), Offset(-30, 0)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 10,
        descripcion:
            'Estira las esquinas hacia afuera y abre el modelo: ¡ya tienes tu barco para navegar!',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-130, -5), Offset(130, -5), Offset(85, 55), Offset(-85, 55)]),
              FormaNueva([Offset(-130, -5), Offset(0, -5), Offset(-85, 55)], color: Color(0xFF3A78C8)),
              FormaNueva([Offset(0, -85), Offset(45, -5), Offset(-45, -5)], reverso: true),
              FormaNueva([Offset(0, -60), Offset(22, -5), Offset(-22, -5)], reverso: true, color: Color(0xFFFFFFFF)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ============ ORIGAMIS DE LA "GUÍA DE ORIGAMI" (PDF, Nivel I) ============
  // Todos parten de un rombo (cuadrado girado 45°) de media diagonal = 140.

  // ---------------- CARA DE CERDITO (pág. 11) ----------------
  List<PasoOrigami> _pasosCerdito() {
    final c = ConstructorOrigami(
      hoja: _rombo,
      colorFrente: const Color(0xFFFFFFFF), // cara blanca hacia arriba
      colorReverso: const Color(0xFFF48FB1), // rosa
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Con el lado blanco hacia ti, dobla y desdobla por la mitad en las dos direcciones para marcar el centro.',
        pliegues: [
          [const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(-60, 0), marca: true)],
          [const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -60), marca: true)],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion: 'Dobla en valle las dos puntas laterales hacia el centro.',
        pliegues: [
          [
            const Pliegue(Offset(-70, -140), Offset(-70, 140), lado: Offset(-110, 0)),
            const Pliegue(Offset(70, -140), Offset(70, 140), lado: Offset(110, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion: 'Dobla hacia abajo por la mitad: la punta de arriba baja hasta la de abajo.',
        pliegues: [
          [const Pliegue(Offset(-90, 0), Offset(90, 0), lado: Offset(0, -60))],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion: 'Sube la punta de abajo con un pequeño triángulo: será el hocico.',
        pliegues: [
          [const Pliegue(Offset(-90, 100), Offset(90, 100), lado: Offset(0, 130))],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion: 'Dobla las dos esquinas de arriba para formar las orejas.',
        pliegues: [
          [
            const Pliegue(Offset(-70, 40), Offset(-30, 0), lado: Offset(-70, 5)),
            const Pliegue(Offset(70, 40), Offset(30, 0), lado: Offset(70, 5)),
          ],
        ],
      ),
      c.pasoFinal(
        numero: 6,
        descripcion: '¡Listo! Con un rotulador negro dibuja los ojos y la nariz del cerdito.',
      ),
    ];
  }

  // ---------------- CABEZA DE PERRO (pág. 13) ----------------
  List<PasoOrigami> _pasosPerro() {
    final c = ConstructorOrigami(
      hoja: _rombo,
      colorFrente: const Color(0xFFFFFFFF),
      colorReverso: const Color(0xFFEF6C00), // naranja
    );
    return [
      c.paso(
        numero: 1,
        descripcion: 'Dobla en valle por la mitad juntando dos puntas: obtendrás un triángulo.',
        pliegues: [
          [const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -60))],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion: 'Dobla otra vez por la mitad, pero solo para marcar el centro (doblar y desdoblar).',
        pliegues: [
          [const Pliegue(Offset(0, 0), Offset(0, 140), lado: Offset(50, 40), marca: true)],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion: 'Dobla las dos puntas de arriba hacia abajo para formar las orejas.',
        pliegues: [
          [
            const Pliegue(Offset(-40, 0), Offset(-100, 40), lado: Offset(-130, 2)),
            const Pliegue(Offset(40, 0), Offset(100, 40), lado: Offset(130, 2)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion: 'Sube hacia arriba un pequeño triángulo de la capa de adelante.',
        pliegues: [
          [const Pliegue(Offset(-70, 90), Offset(70, 90), lado: Offset(0, 125), capas: 1)],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion: 'Dobla e introduce hacia el medio el triángulo que quedó abajo.',
        pliegues: [
          [
            const Pliegue(Offset(-70, 90), Offset(70, 90),
                lado: Offset(0, 125), capas: 1, detras: true),
          ],
        ],
      ),
      c.pasoFinal(
        numero: 6,
        descripcion: '¡Listo! Pinta los ojos y la punta del hocico como nariz.',
      ),
    ];
  }

  // ---------------- CABEZA DE GATO (pág. 18) ----------------
  List<PasoOrigami> _pasosGato() {
    final c = ConstructorOrigami(
      hoja: _rombo,
      colorFrente: const Color(0xFFFFFFFF),
      colorReverso: const Color(0xFFBC8F73), // café
    );
    return [
      c.paso(
        numero: 1,
        descripcion: 'Dobla en valle por la mitad juntando dos puntas: obtendrás un triángulo.',
        pliegues: [
          [const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -60))],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion: 'Dobla de nuevo por la mitad solo para marcar el centro (doblar y desdoblar).',
        pliegues: [
          [const Pliegue(Offset(0, 0), Offset(0, 140), lado: Offset(50, 40), marca: true)],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion: 'Dobla las dos puntas horizontales hacia arriba para formar las orejas.',
        pliegues: [
          [
            const Pliegue(Offset(-95, 0), Offset(-50, 60), lado: Offset(-130, 2)),
            const Pliegue(Offset(95, 0), Offset(50, 60), lado: Offset(130, 2)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion: 'Da la vuelta a la figura.',
        pliegues: [
          [const Pliegue.voltear()],
        ],
      ),
      c.pasoFinal(
        numero: 5,
        descripcion: '¡Listo! Pinta los ojos, la nariz y los bigotes del gato.',
      ),
    ];
  }

  // ---------------- CABEZA DE ZORRO (pág. 16) ----------------
  List<PasoOrigami> _pasosZorro() {
    final c = ConstructorOrigami(
      hoja: _rombo,
      colorFrente: const Color(0xFFFFFFFF),
      colorReverso: const Color(0xFFF0A032), // naranja claro
    );
    return [
      c.paso(
        numero: 1,
        descripcion: 'Dobla en valle por la mitad juntando dos puntas: obtendrás un triángulo.',
        pliegues: [
          [const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -60))],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion: 'Dobla los dos triángulos de las esquinas hacia arriba para formar las orejas.',
        pliegues: [
          [
            const Pliegue(Offset(-80, 0), Offset(-40, 70), lado: Offset(-130, 2)),
            const Pliegue(Offset(80, 0), Offset(40, 70), lado: Offset(130, 2)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion: 'Da la vuelta a la figura.',
        pliegues: [
          [const Pliegue.voltear()],
        ],
      ),
      c.pasoFinal(
        numero: 4,
        descripcion: '¡Listo! Pinta los ojos y la punta del hocico como nariz.',
      ),
    ];
  }

  // ============ ORIGAMIS DEL MANUAL "ORIGAWI" ============
  // Los pasos con Pliegue.reemplazar son transformaciones (aplastar, pliegue
  // inverso, inflar, ensamblar): se animan como un cambio de forma.

  // ---------------- PERRITO ----------------
  List<PasoOrigami> _pasosPerrito() {
    final c = ConstructorOrigami(
      hoja: const [Offset(0, -140), Offset(140, 0), Offset(0, 140), Offset(-140, 0)],
      colorFrente: const Color(0xFFFFFFFF),
      colorReverso: const Color(0xFFA06E3C),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Marca las dos diagonales del cuadrado: dobla y desdobla en valle en las dos direcciones.',
        pliegues: [
          [
            const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(-60, 0), marca: true),
          ],
          [
            const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -60), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Dobla las esquinas izquierda y derecha hacia el punto central, dejando una franja vertical al centro.',
        pliegues: [
          [
            const Pliegue(Offset(-70, -140), Offset(-70, 140), lado: Offset(-110, 0)),
            const Pliegue(Offset(70, -140), Offset(70, 140), lado: Offset(110, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Dobla toda la pieza por la mitad verticalmente, llevando la mitad derecha hacia atrás.',
        pliegues: [
          [
            const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(100, 0), detras: true),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Gira la figura en horizontal: el cuerpo queda de lado.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-140, 0), Offset(-70, -70), Offset(70, -70), Offset(140, 0)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Forma la cabeza: dobla la esquina izquierda hacia abajo y marca la oreja caída y el hocico.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-60, -30), Offset(130, -30), Offset(150, 40), Offset(-60, 40)], reverso: true),
              FormaNueva([Offset(-140, -20), Offset(-70, -75), Offset(-50, 40)], reverso: true),
              FormaNueva([Offset(-70, -75), Offset(-45, -30), Offset(-95, -15)], reverso: true, color: Color(0xFF7D552D)),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 6,
        descripcion:
            'Levanta ligeramente la esquina derecha para formar la cola y dibuja el ojo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-60, -30), Offset(130, -30), Offset(150, 40), Offset(-60, 40)], reverso: true),
              FormaNueva([Offset(-50, 40), Offset(150, 40), Offset(10, -30)], reverso: true, color: Color(0xFFB98750)),
              FormaNueva([Offset(-140, -20), Offset(-70, -75), Offset(-50, 40)], reverso: true),
              FormaNueva([Offset(-70, -75), Offset(-45, -30), Offset(-95, -15)], reverso: true, color: Color(0xFF7D552D)),
              FormaNueva([Offset(130, -30), Offset(165, -75), Offset(150, 40)], reverso: true),
              FormaNueva([Offset(-95, -28), Offset(-96.5, -24.5), Offset(-100, -23), Offset(-103.5, -24.5), Offset(-105, -28), Offset(-103.5, -31.5), Offset(-100, -33), Offset(-96.5, -31.5)], reverso: true, color: Color(0xFF1E140A)),
              FormaNueva([Offset(-133, -18), Offset(-134.5, -14.5), Offset(-138, -13), Offset(-141.5, -14.5), Offset(-143, -18), Offset(-141.5, -21.5), Offset(-138, -23), Offset(-134.5, -21.5)], reverso: true, color: Color(0xFF141414)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- GRULLA ----------------
  List<PasoOrigami> _pasosGrulla() {
    final c = ConstructorOrigami(
      hoja: const [Offset(-100, -100), Offset(100, -100), Offset(100, 100), Offset(-100, 100)],
      colorFrente: const Color(0xFFE7FAE9),
      colorReverso: const Color(0xFF2ECC40),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Marca los pliegues: dobla y desdobla las dos medianas y las dos diagonales del cuadrado.',
        pliegues: [
          [
            const Pliegue(Offset(0, -100), Offset(0, 100), lado: Offset(-50, 0), marca: true),
          ],
          [
            const Pliegue(Offset(-100, 0), Offset(100, 0), lado: Offset(0, -50), marca: true),
          ],
          [
            const Pliegue(Offset(-100, -100), Offset(100, 100), lado: Offset(60, -60), marca: true),
          ],
          [
            const Pliegue(Offset(100, -100), Offset(-100, 100), lado: Offset(-60, -60), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Colapsa el papel por los pliegues para formar la base preliminar (cuadrado pequeño con abertura abajo).',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -100), Offset(0, 100), Offset(-100, 0)]),
              FormaNueva([Offset(0, -100), Offset(100, 0), Offset(0, 100)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Forma la base del pájaro: lleva los bordes al centro, levanta la solapa y aplasta formando un rombo alargado. Repite atrás.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -120), Offset(0, 120), Offset(-48, 0)]),
              FormaNueva([Offset(0, -120), Offset(48, 0), Offset(0, 120)], reverso: true),
              FormaNueva([Offset(-48, 0), Offset(0, 30), Offset(0, 120)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Adelgaza las dos puntas inferiores y, con un pliegue inverso interior, súbelas: serán el cuello y la cola.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-70, 0), Offset(0, -35), Offset(70, 0), Offset(0, 45)], reverso: true),
              FormaNueva([Offset(-25, 5), Offset(-30.1, -17.4), Offset(-38.7, -37.2), Offset(-50.1, -54.7), Offset(-64.4, -70), Offset(-81.4, -83.1), Offset(-102, -93.5), Offset(-96.8, -71.1), Offset(-88.2, -51.3), Offset(-76.9, -33.8), Offset(-62.6, -18.5), Offset(-45.5, -5.4)], reverso: true, color: Color(0xFF24AA34)),
              FormaNueva([Offset(25, 5), Offset(44, -3.4), Offset(59.5, -14.6), Offset(72.3, -27.9), Offset(82.1, -43.5), Offset(89.1, -61.2), Offset(92.7, -81.7), Offset(73.7, -73.2), Offset(58.2, -62.1), Offset(45.5, -48.8), Offset(35.6, -33.2), Offset(28.6, -15.5)], reverso: true, color: Color(0xFF24AA34)),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Haz un pequeño pliegue inverso en la punta del cuello para formar la cabeza y abre las alas.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-5, -5), Offset(-150, -45), Offset(-25, 35)], reverso: true, color: Color(0xFF78E082)),
              FormaNueva([Offset(5, -5), Offset(150, -45), Offset(25, 35)], reverso: true, color: Color(0xFF78E082)),
              FormaNueva([Offset(-70, 0), Offset(0, -35), Offset(70, 0), Offset(0, 45)], reverso: true),
              FormaNueva([Offset(-25, 5), Offset(-30.1, -17.4), Offset(-38.7, -37.2), Offset(-50.1, -54.7), Offset(-64.4, -70), Offset(-81.4, -83.1), Offset(-102, -93.5), Offset(-96.8, -71.1), Offset(-88.2, -51.3), Offset(-76.9, -33.8), Offset(-62.6, -18.5), Offset(-45.5, -5.4)], reverso: true, color: Color(0xFF24AA34)),
              FormaNueva([Offset(25, 5), Offset(44, -3.4), Offset(59.5, -14.6), Offset(72.3, -27.9), Offset(82.1, -43.5), Offset(89.1, -61.2), Offset(92.7, -81.7), Offset(73.7, -73.2), Offset(58.2, -62.1), Offset(45.5, -48.8), Offset(35.6, -33.2), Offset(28.6, -15.5)], reverso: true, color: Color(0xFF24AA34)),
              FormaNueva([Offset(-102, -93), Offset(-137, -86), Offset(-112, -108)], color: Color(0xFFF0A028)),
              FormaNueva([Offset(-107, -97), Offset(-108.5, -94.4), Offset(-111.5, -94.4), Offset(-113, -97), Offset(-111.5, -99.6), Offset(-108.5, -99.6)], color: Color(0xFF141414)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- FLOR DE LOTO ----------------
  List<PasoOrigami> _pasosFlorLoto() {
    final c = ConstructorOrigami(
      hoja: const [Offset(-100, -100), Offset(100, -100), Offset(100, 100), Offset(-100, 100)],
      colorFrente: const Color(0xFFFFE2EC),
      colorReverso: const Color(0xFFF06292),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Marca las dos diagonales y lleva las cuatro esquinas al punto central.',
        pliegues: [
          [
            const Pliegue(Offset(-100, -100), Offset(100, 100), lado: Offset(60, -60), marca: true),
          ],
          [
            const Pliegue(Offset(100, -100), Offset(-100, 100), lado: Offset(-60, -60), marca: true),
          ],
          [
            const Pliegue(Offset(-150, 50), Offset(50, -150), lado: Offset(-100, -100)),
            const Pliegue(Offset(-50, -150), Offset(150, 50), lado: Offset(100, -100)),
            const Pliegue(Offset(150, -50), Offset(-50, 150), lado: Offset(100, 100)),
            const Pliegue(Offset(50, 150), Offset(-150, -50), lado: Offset(-100, 100)),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Vuelve a doblar las esquinas, que ahora están en el centro, hacia el centro por segunda vez.',
        pliegues: [
          [
            const Pliegue(Offset(-100, -50), Offset(100, -50), lado: Offset(0, -100)),
            const Pliegue(Offset(50, -100), Offset(50, 100), lado: Offset(100, 0)),
            const Pliegue(Offset(100, 50), Offset(-100, 50), lado: Offset(0, 100)),
            const Pliegue(Offset(-50, 100), Offset(-50, -100), lado: Offset(-100, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Repite una tercera vez: deberías tener un cuadrado pequeño y grueso.',
        pliegues: [
          [
            const Pliegue(Offset(-75, 25), Offset(25, -75), lado: Offset(-50, -50)),
            const Pliegue(Offset(-25, -75), Offset(75, 25), lado: Offset(50, -50)),
            const Pliegue(Offset(75, -25), Offset(-25, 75), lado: Offset(50, 50)),
            const Pliegue(Offset(25, 75), Offset(-75, -25), lado: Offset(-50, 50)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Dale la vuelta al papel con cuidado para que no se abran los pliegues.',
        pliegues: [
          [
            const Pliegue.voltear(),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Dobla las cuatro esquinas al centro y tira de las capas desde atrás hacia el frente para formar los pétalos.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, 0), Offset(16.7, -19.2), Offset(25.8, -38.3), Offset(29, -57.5), Offset(25.8, -76.7), Offset(16.7, -95.8), Offset(0, -115), Offset(-16.7, -95.8), Offset(-25.8, -76.7), Offset(-29, -57.5), Offset(-25.8, -38.3), Offset(-16.7, -19.2)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(25.3, -1.8), Offset(45.4, -8.8), Offset(61.2, -20.2), Offset(72.5, -35.9), Offset(79.5, -56), Offset(81.3, -81.3), Offset(56, -79.5), Offset(35.9, -72.5), Offset(20.2, -61.2), Offset(8.8, -45.4), Offset(1.8, -25.3)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(19.2, 16.7), Offset(38.3, 25.8), Offset(57.5, 29), Offset(76.7, 25.8), Offset(95.8, 16.7), Offset(115, 0), Offset(95.8, -16.7), Offset(76.7, -25.8), Offset(57.5, -29), Offset(38.3, -25.8), Offset(19.2, -16.7)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(1.8, 25.3), Offset(8.8, 45.4), Offset(20.2, 61.2), Offset(35.9, 72.5), Offset(56, 79.5), Offset(81.3, 81.3), Offset(79.5, 56), Offset(72.5, 35.9), Offset(61.2, 20.2), Offset(45.4, 8.8), Offset(25.3, 1.8)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(-16.7, 19.2), Offset(-25.8, 38.3), Offset(-29, 57.5), Offset(-25.8, 76.7), Offset(-16.7, 95.8), Offset(0, 115), Offset(16.7, 95.8), Offset(25.8, 76.7), Offset(29, 57.5), Offset(25.8, 38.3), Offset(16.7, 19.2)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(-25.3, 1.8), Offset(-45.4, 8.8), Offset(-61.2, 20.2), Offset(-72.5, 35.9), Offset(-79.5, 56), Offset(-81.3, 81.3), Offset(-56, 79.5), Offset(-35.9, 72.5), Offset(-20.2, 61.2), Offset(-8.8, 45.4), Offset(-1.8, 25.3)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(-19.2, -16.7), Offset(-38.3, -25.8), Offset(-57.5, -29), Offset(-76.7, -25.8), Offset(-95.8, -16.7), Offset(-115, 0), Offset(-95.8, 16.7), Offset(-76.7, 25.8), Offset(-57.5, 29), Offset(-38.3, 25.8), Offset(-19.2, 16.7)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(-1.8, -25.3), Offset(-8.8, -45.4), Offset(-20.2, -61.2), Offset(-35.9, -72.5), Offset(-56, -79.5), Offset(-81.3, -81.3), Offset(-79.5, -56), Offset(-72.5, -35.9), Offset(-61.2, -20.2), Offset(-45.4, -8.8), Offset(-25.3, -1.8)], color: Color(0xFFF8BBD0)),
              FormaNueva([Offset(0, 0), Offset(18.3, -8.3), Offset(31, -18.9), Offset(39, -31.5), Offset(42.2, -46), Offset(40.8, -62.5), Offset(33.7, -81.3), Offset(15.3, -73), Offset(2.7, -62.4), Offset(-5.3, -49.8), Offset(-8.5, -35.3), Offset(-7.1, -18.8)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(18.8, 7.1), Offset(35.3, 8.5), Offset(49.8, 5.3), Offset(62.4, -2.7), Offset(73, -15.3), Offset(81.3, -33.7), Offset(62.5, -40.8), Offset(46, -42.2), Offset(31.5, -39), Offset(18.9, -31), Offset(8.3, -18.3)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(8.3, 18.3), Offset(18.9, 31), Offset(31.5, 39), Offset(46, 42.2), Offset(62.5, 40.8), Offset(81.3, 33.7), Offset(73, 15.3), Offset(62.4, 2.7), Offset(49.8, -5.3), Offset(35.3, -8.5), Offset(18.8, -7.1)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(-7.1, 18.8), Offset(-8.5, 35.3), Offset(-5.3, 49.8), Offset(2.7, 62.4), Offset(15.3, 73), Offset(33.7, 81.3), Offset(40.8, 62.5), Offset(42.2, 46), Offset(39, 31.5), Offset(31, 18.9), Offset(18.3, 8.3)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(-18.3, 8.3), Offset(-31, 18.9), Offset(-39, 31.5), Offset(-42.2, 46), Offset(-40.8, 62.5), Offset(-33.7, 81.3), Offset(-15.3, 73), Offset(-2.7, 62.4), Offset(5.3, 49.8), Offset(8.5, 35.3), Offset(7.1, 18.8)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(-18.8, -7.1), Offset(-35.3, -8.5), Offset(-49.8, -5.3), Offset(-62.4, 2.7), Offset(-73, 15.3), Offset(-81.3, 33.7), Offset(-62.5, 40.8), Offset(-46, 42.2), Offset(-31.5, 39), Offset(-18.9, 31), Offset(-8.3, 18.3)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(-8.3, -18.3), Offset(-18.9, -31), Offset(-31.5, -39), Offset(-46, -42.2), Offset(-62.5, -40.8), Offset(-81.3, -33.7), Offset(-73, -15.3), Offset(-62.4, -2.7), Offset(-49.8, 5.3), Offset(-35.3, 8.5), Offset(-18.8, 7.1)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(7.1, -18.8), Offset(8.5, -35.3), Offset(5.3, -49.8), Offset(-2.7, -62.4), Offset(-15.3, -73), Offset(-33.7, -81.3), Offset(-40.8, -62.5), Offset(-42.2, -46), Offset(-39, -31.5), Offset(-31, -18.9), Offset(-18.3, -8.3)], color: Color(0xFFF48FB1)),
              FormaNueva([Offset(0, 0), Offset(8.6, -9.7), Offset(13.4, -19.3), Offset(15, -29), Offset(13.4, -38.7), Offset(8.6, -48.3), Offset(0, -58), Offset(-8.6, -48.3), Offset(-13.4, -38.7), Offset(-15, -29), Offset(-13.4, -19.3), Offset(-8.6, -9.7)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(12.9, -0.7), Offset(23.1, -4.2), Offset(31.1, -9.9), Offset(36.8, -17.9), Offset(40.3, -28.1), Offset(41, -41), Offset(28.1, -40.3), Offset(17.9, -36.8), Offset(9.9, -31.1), Offset(4.2, -23.1), Offset(0.7, -12.9)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(9.7, 8.6), Offset(19.3, 13.4), Offset(29, 15), Offset(38.7, 13.4), Offset(48.3, 8.6), Offset(58, 0), Offset(48.3, -8.6), Offset(38.7, -13.4), Offset(29, -15), Offset(19.3, -13.4), Offset(9.7, -8.6)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(0.7, 12.9), Offset(4.2, 23.1), Offset(9.9, 31.1), Offset(17.9, 36.8), Offset(28.1, 40.3), Offset(41, 41), Offset(40.3, 28.1), Offset(36.8, 17.9), Offset(31.1, 9.9), Offset(23.1, 4.2), Offset(12.9, 0.7)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(-8.6, 9.7), Offset(-13.4, 19.3), Offset(-15, 29), Offset(-13.4, 38.7), Offset(-8.6, 48.3), Offset(0, 58), Offset(8.6, 48.3), Offset(13.4, 38.7), Offset(15, 29), Offset(13.4, 19.3), Offset(8.6, 9.7)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(-12.9, 0.7), Offset(-23.1, 4.2), Offset(-31.1, 9.9), Offset(-36.8, 17.9), Offset(-40.3, 28.1), Offset(-41, 41), Offset(-28.1, 40.3), Offset(-17.9, 36.8), Offset(-9.9, 31.1), Offset(-4.2, 23.1), Offset(-0.7, 12.9)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(-9.7, -8.6), Offset(-19.3, -13.4), Offset(-29, -15), Offset(-38.7, -13.4), Offset(-48.3, -8.6), Offset(-58, 0), Offset(-48.3, 8.6), Offset(-38.7, 13.4), Offset(-29, 15), Offset(-19.3, 13.4), Offset(-9.7, 8.6)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(0, 0), Offset(-0.7, -12.9), Offset(-4.2, -23.1), Offset(-9.9, -31.1), Offset(-17.9, -36.8), Offset(-28.1, -40.3), Offset(-41, -41), Offset(-40.3, -28.1), Offset(-36.8, -17.9), Offset(-31.1, -9.9), Offset(-23.1, -4.2), Offset(-12.9, -0.7)], color: Color(0xFFEC407A)),
              FormaNueva([Offset(13, 0), Offset(10.5, 7.6), Offset(4, 12.4), Offset(-4, 12.4), Offset(-10.5, 7.6), Offset(-13, 0), Offset(-10.5, -7.6), Offset(-4, -12.4), Offset(4, -12.4), Offset(10.5, -7.6)], color: Color(0xFFFFD54F)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- PALOMA ----------------
  List<PasoOrigami> _pasosPaloma() {
    final c = ConstructorOrigami(
      hoja: const [Offset(0, -140), Offset(140, 0), Offset(0, 140), Offset(-140, 0)],
      colorFrente: const Color(0xFFFFFFFF),
      colorReverso: const Color(0xFFC5D42E),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Dobla el rombo por la mitad (de arriba hacia abajo) y desdobla para marcar.',
        pliegues: [
          [
            const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -60), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Dobla ahora de lado a lado y desdobla para marcar el centro.',
        pliegues: [
          [
            const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(-60, 0), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Dobla por la mitad formando un triángulo.',
        pliegues: [
          [
            const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(100, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Dobla el triángulo hacia el otro lado: queda una tira alta con una punta.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-30, -140), Offset(30, -140), Offset(30, 140), Offset(-30, 140)], reverso: true),
              FormaNueva([Offset(30, -60), Offset(130, 0), Offset(30, 60)]),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Abre el bolsillo y aplástalo formando un rombo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-30, -140), Offset(30, -140), Offset(30, 140), Offset(-30, 140)], reverso: true),
              FormaNueva([Offset(0, -70), Offset(70, 0), Offset(0, 70), Offset(-70, 0)]),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 6,
        descripcion:
            'Levanta la solapa hacia arriba: las puntas se abren como un embudo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-110, -70), Offset(110, -70), Offset(0, 40)], reverso: true),
              FormaNueva([Offset(-20, -70), Offset(20, -70), Offset(20, 130), Offset(0, 140), Offset(-20, 130)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 7,
        descripcion:
            'Forma el cuerpo: sube el ala y la cola.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-60, 30), Offset(-20, -130), Offset(40, 30)], reverso: true, color: Color(0xFFAAB928)),
              FormaNueva([Offset(10, 30), Offset(150, -50), Offset(60, 60)], reverso: true, color: Color(0xFFD4E13C)),
              FormaNueva([Offset(-100, 30), Offset(150, 60), Offset(60, 110), Offset(-60, 110)], reverso: true),
              FormaNueva([Offset(-30, 110), Offset(60, 110), Offset(40, 75)], color: Color(0xFFFFFFFF)),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 8,
        descripcion:
            'Realiza un pliegue inverso en la punta delantera para formar la cabeza.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-60, 30), Offset(-20, -130), Offset(40, 30)], reverso: true, color: Color(0xFFAAB928)),
              FormaNueva([Offset(10, 30), Offset(150, -50), Offset(60, 60)], reverso: true, color: Color(0xFFD4E13C)),
              FormaNueva([Offset(-100, 30), Offset(150, 60), Offset(60, 110), Offset(-60, 110)], reverso: true),
              FormaNueva([Offset(-30, 110), Offset(60, 110), Offset(40, 75)], color: Color(0xFFFFFFFF)),
              FormaNueva([Offset(-130, 10), Offset(-80, 0), Offset(-60, 40), Offset(-120, 50)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 9,
        descripcion:
            'Marca el pico con otro pliegue inverso y dibuja el ojo. ¡Paloma lista!',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-60, 30), Offset(-20, -130), Offset(40, 30)], reverso: true, color: Color(0xFFAAB928)),
              FormaNueva([Offset(10, 30), Offset(150, -50), Offset(60, 60)], reverso: true, color: Color(0xFFD4E13C)),
              FormaNueva([Offset(-100, 30), Offset(150, 60), Offset(60, 110), Offset(-60, 110)], reverso: true),
              FormaNueva([Offset(-30, 110), Offset(60, 110), Offset(40, 75)], color: Color(0xFFFFFFFF)),
              FormaNueva([Offset(-130, 10), Offset(-80, 0), Offset(-60, 40), Offset(-120, 50)], reverso: true),
              FormaNueva([Offset(-130, 10), Offset(-160, 35), Offset(-120, 50)], reverso: true, color: Color(0xFFE69628)),
              FormaNueva([Offset(-91, 22), Offset(-93.1, 26.9), Offset(-98, 29), Offset(-102.9, 26.9), Offset(-105, 22), Offset(-102.9, 17.1), Offset(-98, 15), Offset(-93.1, 17.1)], reverso: true, color: Color(0xFF191919)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- LIRIO ----------------
  List<PasoOrigami> _pasosLirio() {
    final c = ConstructorOrigami(
      hoja: const [Offset(0, -140), Offset(140, 0), Offset(0, 140), Offset(-140, 0)],
      colorFrente: const Color(0xFFFFF59D),
      colorReverso: const Color(0xFFFBC02D),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Dobla el papel por la mitad y desdobla para marcar el eje central.',
        pliegues: [
          [
            const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(-60, 0), marca: true),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Con la punta hacia arriba, lleva el borde inferior derecho hacia el centro.',
        pliegues: [
          [
            const Pliegue(Offset(0, 140), Offset(82, -58), lado: Offset(110, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Haz lo mismo con el borde inferior izquierdo: queda un rombo alargado.',
        pliegues: [
          [
            const Pliegue(Offset(0, 140), Offset(-82, -58), lado: Offset(-110, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Dobla la punta de abajo hacia arriba por la línea horizontal.',
        pliegues: [
          [
            const Pliegue(Offset(-100, 40), Offset(100, 40), lado: Offset(0, 120)),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Levanta una solapa y aplástala formando un pequeño triángulo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -130), Offset(50, 0), Offset(0, 130), Offset(-50, 0)]),
              FormaNueva([Offset(-50, 0), Offset(0, 45), Offset(50, 0)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 6,
        descripcion:
            'Abre la solapa lateral hacia afuera.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -130), Offset(45, 0), Offset(0, 130), Offset(-45, 0)]),
              FormaNueva([Offset(0, -20), Offset(45, 0), Offset(25, 50), Offset(0, 40)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 7,
        descripcion:
            'Repite del otro lado para abrir los dos costados.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -130), Offset(45, 0), Offset(0, 130), Offset(-45, 0)]),
              FormaNueva([Offset(0, -20), Offset(60, 10), Offset(25, 60)], reverso: true),
              FormaNueva([Offset(0, -20), Offset(-60, 10), Offset(-25, 60)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 8,
        descripcion:
            'Aplana y alarga las puntas: ya se ve la silueta del capullo.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -140), Offset(30, -20), Offset(0, 120), Offset(-30, -20)]),
              FormaNueva([Offset(0, -100), Offset(50, 10), Offset(0, 60)], reverso: true),
              FormaNueva([Offset(0, -100), Offset(-50, 10), Offset(0, 60)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 9,
        descripcion:
            'Abre los pétalos hacia afuera y cúrvalos con los dedos. ¡Lirio listo!',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-7, 110), Offset(7, 110), Offset(6, -5), Offset(-6, -5)], color: Color(0xFF588C3C)),
              FormaNueva([Offset(0, -5), Offset(-12.7, -32.9), Offset(-29.5, -53.9), Offset(-49.5, -69.3), Offset(-72.8, -78.9), Offset(-99.4, -82.9), Offset(-129.9, -80), Offset(-117.2, -52.1), Offset(-100.4, -31.1), Offset(-80.5, -15.7), Offset(-57.1, -6.1), Offset(-30.6, -2.1)], reverso: true, color: Color(0xFFF9D73C)),
              FormaNueva([Offset(0, -5), Offset(30.6, -2.1), Offset(57.1, -6.1), Offset(80.5, -15.7), Offset(100.4, -31.1), Offset(117.2, -52.1), Offset(129.9, -80), Offset(99.4, -82.9), Offset(72.8, -78.9), Offset(49.5, -69.3), Offset(29.5, -53.9), Offset(12.7, -32.9)], reverso: true, color: Color(0xFFF9D73C)),
              FormaNueva([Offset(0, -5), Offset(20.1, -31.7), Offset(31.2, -58.3), Offset(35, -85), Offset(31.2, -111.7), Offset(20.1, -138.3), Offset(0, -165), Offset(-20.1, -138.3), Offset(-31.2, -111.7), Offset(-35, -85), Offset(-31.2, -58.3), Offset(-20.1, -31.7)], reverso: true, color: Color(0xFFFCE664)),
              FormaNueva([Offset(0, -5), Offset(4.4, -24.8), Offset(4, -42.6), Offset(-0.2, -58.9), Offset(-8.4, -73.5), Offset(-20.6, -86.6), Offset(-37.5, -97.7), Offset(-41.9, -78), Offset(-41.5, -60.1), Offset(-37.3, -43.9), Offset(-29, -29.2), Offset(-16.9, -16.1)], color: Color(0xFFF0B928)),
              FormaNueva([Offset(0, -5), Offset(16.9, -16.1), Offset(29, -29.2), Offset(37.3, -43.9), Offset(41.5, -60.1), Offset(41.9, -78), Offset(37.5, -97.7), Offset(20.6, -86.6), Offset(8.4, -73.5), Offset(0.2, -58.9), Offset(-4, -42.6), Offset(-4.4, -24.8)], color: Color(0xFFF0B928)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- CUBO SONOBE ----------------
  List<PasoOrigami> _pasosCubo() {
    final c = ConstructorOrigami(
      hoja: const [Offset(-100, -100), Offset(100, -100), Offset(100, 100), Offset(-100, 100)],
      colorFrente: const Color(0xFF7CC838),
      colorReverso: const Color(0xFFBEE896),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Dobla el cuadrado por la mitad verticalmente y desdobla. Lleva los bordes izquierdo y derecho hacia la línea central formando una puerta.',
        piezas: 'Repite este módulo 6 veces (necesitas 6 cuadrados iguales).',
        pliegues: [
          [
            const Pliegue(Offset(0, -100), Offset(0, 100), lado: Offset(-50, 0), marca: true),
          ],
          [
            const Pliegue(Offset(-50, -100), Offset(-50, 100), lado: Offset(-80, 0)),
            const Pliegue(Offset(50, -100), Offset(50, 100), lado: Offset(80, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Dobla la esquina superior izquierda y la inferior derecha hacia la línea central.',
        piezas: 'Módulo 1 de 6.',
        pliegues: [
          [
            const Pliegue(Offset(-50, -50), Offset(0, -100), lado: Offset(-48, -98)),
            const Pliegue(Offset(50, 50), Offset(0, 100), lado: Offset(48, 98)),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Encaja los bordes bajo las solapas formando un paralelogramo y dobla las dos puntas hacia atrás: unidad con dos bolsillos y dos lengüetas.',
        piezas: 'Módulo 1 de 6.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-70, -35), Offset(10, -75), Offset(70, 35), Offset(-10, 75)]),
              FormaNueva([Offset(-70, -35), Offset(-40, -75), Offset(10, -75)], reverso: true),
              FormaNueva([Offset(70, 35), Offset(40, 75), Offset(-10, 75)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Repite hasta tener los 6 módulos.',
        piezas: 'Piezas terminadas: 6 de 6.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(-158.5, -89.2), Offset(-114.5, -111.2), Offset(-81.5, -50.8), Offset(-125.5, -28.8)]),
              FormaNueva([Offset(-158.5, -89.2), Offset(-142, -111.2), Offset(-114.5, -111.2)], reverso: true),
              FormaNueva([Offset(-81.5, -50.8), Offset(-98, -28.8), Offset(-125.5, -28.8)], reverso: true),
              FormaNueva([Offset(-158.5, 50.8), Offset(-114.5, 28.8), Offset(-81.5, 89.2), Offset(-125.5, 111.2)]),
              FormaNueva([Offset(-158.5, 50.8), Offset(-142, 28.8), Offset(-114.5, 28.8)], reverso: true),
              FormaNueva([Offset(-81.5, 89.2), Offset(-98, 111.2), Offset(-125.5, 111.2)], reverso: true),
              FormaNueva([Offset(-38.5, -89.2), Offset(5.5, -111.2), Offset(38.5, -50.8), Offset(-5.5, -28.8)]),
              FormaNueva([Offset(-38.5, -89.2), Offset(-22, -111.2), Offset(5.5, -111.2)], reverso: true),
              FormaNueva([Offset(38.5, -50.8), Offset(22, -28.8), Offset(-5.5, -28.8)], reverso: true),
              FormaNueva([Offset(-38.5, 50.8), Offset(5.5, 28.8), Offset(38.5, 89.2), Offset(-5.5, 111.2)]),
              FormaNueva([Offset(-38.5, 50.8), Offset(-22, 28.8), Offset(5.5, 28.8)], reverso: true),
              FormaNueva([Offset(38.5, 89.2), Offset(22, 111.2), Offset(-5.5, 111.2)], reverso: true),
              FormaNueva([Offset(81.5, -89.2), Offset(125.5, -111.2), Offset(158.5, -50.8), Offset(114.5, -28.8)]),
              FormaNueva([Offset(81.5, -89.2), Offset(98, -111.2), Offset(125.5, -111.2)], reverso: true),
              FormaNueva([Offset(158.5, -50.8), Offset(142, -28.8), Offset(114.5, -28.8)], reverso: true),
              FormaNueva([Offset(81.5, 50.8), Offset(125.5, 28.8), Offset(158.5, 89.2), Offset(114.5, 111.2)]),
              FormaNueva([Offset(81.5, 50.8), Offset(98, 28.8), Offset(125.5, 28.8)], reverso: true),
              FormaNueva([Offset(158.5, 89.2), Offset(142, 111.2), Offset(114.5, 111.2)], reverso: true),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Inserta las lengüetas de cada módulo en los bolsillos de los módulos vecinos, en ángulo recto, hasta cerrar las 6 caras. ¡Cubo listo!',
        piezas: 'Sin pegamento.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, -110), Offset(95, -55), Offset(0, 0), Offset(-95, -55)], reverso: true, color: Color(0xFFC8EBA0)),
              FormaNueva([Offset(-95, -55), Offset(0, 0), Offset(0, 110), Offset(-95, 55)], color: Color(0xFF7CC838)),
              FormaNueva([Offset(95, -55), Offset(0, 0), Offset(0, 110), Offset(95, 55)], color: Color(0xFF5CA528)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- KUSUDAMA ----------------
  List<PasoOrigami> _pasosKusudama() {
    final c = ConstructorOrigami(
      hoja: const [Offset(-100, -100), Offset(100, -100), Offset(100, 100), Offset(-100, 100)],
      colorFrente: const Color(0xFFFFE0B2),
      colorReverso: const Color(0xFFFF8A65),
    );
    return [
      c.paso(
        numero: 1,
        descripcion:
            'Toma un cuadrado y lleva las cuatro esquinas al centro.',
        piezas: 'Necesitas 5 o 6 hojas iguales.',
        pliegues: [
          [
            const Pliegue(Offset(-150, 50), Offset(50, -150), lado: Offset(-100, -100)),
            const Pliegue(Offset(-50, -150), Offset(150, 50), lado: Offset(100, -100)),
            const Pliegue(Offset(150, -50), Offset(-50, 150), lado: Offset(100, 100)),
            const Pliegue(Offset(50, 150), Offset(-150, -50), lado: Offset(-100, 100)),
          ],
        ],
      ),
      c.paso(
        numero: 2,
        descripcion:
            'Dale la vuelta al papel.',
        piezas: 'Pétalo 1 de 5.',
        pliegues: [
          [
            const Pliegue.voltear(),
          ],
        ],
      ),
      c.paso(
        numero: 3,
        descripcion:
            'Vuelve a doblar las cuatro esquinas al centro.',
        piezas: 'Pétalo 1 de 5.',
        pliegues: [
          [
            const Pliegue(Offset(-100, -50), Offset(100, -50), lado: Offset(0, -100)),
            const Pliegue(Offset(50, -100), Offset(50, 100), lado: Offset(100, 0)),
            const Pliegue(Offset(100, 50), Offset(-100, 50), lado: Offset(0, 100)),
            const Pliegue(Offset(-50, 100), Offset(-50, -100), lado: Offset(-100, 0)),
          ],
        ],
      ),
      c.paso(
        numero: 4,
        descripcion:
            'Abre los bolsillos laterales, aplánalos en rombo, dobla las puntas al centro y abre el pétalo.',
        piezas: 'Repite hasta tener 5 pétalos.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, 0), Offset(23, -23.3), Offset(35.7, -46.7), Offset(40, -70), Offset(35.7, -93.3), Offset(23, -116.7), Offset(0, -140), Offset(-23, -116.7), Offset(-35.7, -93.3), Offset(-40, -70), Offset(-35.7, -46.7), Offset(-23, -23.3)], color: Color(0xFFFF8A65)),
              FormaNueva([Offset(0, 0), Offset(11.5, -15), Offset(17.8, -30), Offset(20, -45), Offset(17.8, -60), Offset(11.5, -75), Offset(0, -90), Offset(-11.5, -75), Offset(-17.8, -60), Offset(-20, -45), Offset(-17.8, -30), Offset(-11.5, -15)], reverso: true, color: Color(0xFFFFAB91)),
            ]),
          ],
        ],
      ),
      c.paso(
        numero: 5,
        descripcion:
            'Une los 5 pétalos por los costados con un poco de pegamento. ¡Flor kusudama lista!',
        piezas: 'Pétalos unidos: 5 de 5.',
        pliegues: [
          [
            const Pliegue.reemplazar([
              FormaNueva([Offset(0, 0), Offset(22.4, -20.8), Offset(34.8, -41.7), Offset(39, -62.5), Offset(34.8, -83.3), Offset(22.4, -104.2), Offset(0, -125), Offset(-22.4, -104.2), Offset(-34.8, -83.3), Offset(-39, -62.5), Offset(-34.8, -41.7), Offset(-22.4, -20.8)], reverso: true, color: Color(0xFFFF8A65)),
              FormaNueva([Offset(0, 0), Offset(26.7, 14.9), Offset(50.4, 20.2), Offset(71.5, 17.8), Offset(90, 7.3), Offset(106, -10.9), Offset(118.9, -38.6), Offset(92.1, -53.5), Offset(68.5, -58.8), Offset(47.4, -56.4), Offset(28.9, -45.9), Offset(12.9, -27.7)], color: Color(0xFFFFAB91)),
              FormaNueva([Offset(0, 0), Offset(-5.9, 30), Offset(-3.6, 54.1), Offset(5.2, 73.5), Offset(20.9, 87.8), Offset(43.1, 97.4), Offset(73.5, 101.1), Offset(79.3, 71.1), Offset(77.1, 47), Offset(68.3, 27.6), Offset(52.6, 13.3), Offset(30.4, 3.7)], reverso: true, color: Color(0xFFFF8A65)),
              FormaNueva([Offset(0, 0), Offset(-30.4, 3.7), Offset(-52.6, 13.3), Offset(-68.3, 27.6), Offset(-77.1, 47), Offset(-79.3, 71.1), Offset(-73.5, 101.1), Offset(-43.1, 97.4), Offset(-20.9, 87.8), Offset(-5.2, 73.5), Offset(3.6, 54.1), Offset(5.9, 30)], color: Color(0xFFFFAB91)),
              FormaNueva([Offset(0, 0), Offset(-12.9, -27.7), Offset(-28.9, -45.9), Offset(-47.4, -56.4), Offset(-68.5, -58.8), Offset(-92.1, -53.5), Offset(-118.9, -38.6), Offset(-106, -10.9), Offset(-90, 7.3), Offset(-71.5, 17.8), Offset(-50.4, 20.2), Offset(-26.7, 14.9)], reverso: true, color: Color(0xFFFF8A65)),
              FormaNueva([Offset(16, 0), Offset(12.9, 9.4), Offset(4.9, 15.2), Offset(-4.9, 15.2), Offset(-12.9, 9.4), Offset(-16, 0), Offset(-12.9, -9.4), Offset(-4.9, -15.2), Offset(4.9, -15.2), Offset(12.9, -9.4)], color: Color(0xFFFFEB3B)),
            ]),
          ],
        ],
      ),
    ];
  }

  // ---------------- LISTA PRINCIPAL ----------------
  Future<List<Origami>> obtenerOrigamisLocales() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      Origami(
        id: '1',
        nombre: 'Avión',
        categoria: 'Transporte',
        dificultad: 'Fácil',
        tipo: 'Acción',
        tiempoEstimado: '5 min',
        colorFondoTarjeta: const Color(0xFFFFE9E3),
        pasos: _pasosAvion(),
      ),
      Origami(
        id: '2',
        nombre: 'Ballena',
        categoria: 'Animales',
        dificultad: 'Fácil',
        tipo: 'Tradicional',
        tiempoEstimado: '6 min',
        colorFondoTarjeta: const Color(0xFFE3E8FF),
        pasos: _pasosBallena(),
      ),
      Origami(
        id: '3',
        nombre: 'Barco',
        categoria: 'Transporte',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '8 min',
        colorFondoTarjeta: const Color(0xFFE3F2FD),
        pasos: _pasosBarco(),
      ),
      Origami(
        id: '4',
        nombre: 'Cerdito',
        categoria: 'Animales',
        dificultad: 'Fácil',
        tipo: 'Tradicional',
        tiempoEstimado: '5 min',
        colorFondoTarjeta: const Color(0xFFFCE4EC),
        pasos: _pasosCerdito(),
      ),
      Origami(
        id: '5',
        nombre: 'Cabeza de perro',
        categoria: 'Animales',
        dificultad: 'Fácil',
        tipo: 'Tradicional',
        tiempoEstimado: '5 min',
        colorFondoTarjeta: const Color(0xFFFFE8D6),
        pasos: _pasosPerro(),
      ),
      Origami(
        id: '6',
        nombre: 'Gato',
        categoria: 'Animales',
        dificultad: 'Fácil',
        tipo: 'Tradicional',
        tiempoEstimado: '5 min',
        colorFondoTarjeta: const Color(0xFFF1E4DA),
        pasos: _pasosGato(),
      ),
      Origami(
        id: '7',
        nombre: 'Zorro',
        categoria: 'Animales',
        dificultad: 'Fácil',
        tipo: 'Acción',
        tiempoEstimado: '4 min',
        colorFondoTarjeta: const Color(0xFFFFF3E0),
        pasos: _pasosZorro(),
      ),
      Origami(
        id: '8',
        nombre: 'Perrito',
        categoria: 'Animales',
        dificultad: 'Fácil',
        tipo: 'Tradicional',
        tiempoEstimado: '6 min',
        colorFondoTarjeta: const Color(0xFFFFE8D6),
        pasos: _pasosPerrito(),
      ),
      Origami(
        id: '9',
        nombre: 'Grulla',
        categoria: 'Animales',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '12 min',
        colorFondoTarjeta: const Color(0xFFDFF5E1),
        pasos: _pasosGrulla(),
      ),
      Origami(
        id: '10',
        nombre: 'Flor de loto',
        categoria: 'Flores',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '10 min',
        colorFondoTarjeta: const Color(0xFFFCE4EC),
        pasos: _pasosFlorLoto(),
      ),
      Origami(
        id: '11',
        nombre: 'Paloma',
        categoria: 'Animales',
        dificultad: 'Difícil',
        tipo: 'Tradicional',
        tiempoEstimado: '15 min',
        colorFondoTarjeta: const Color(0xFFF4F8D0),
        pasos: _pasosPaloma(),
      ),
      Origami(
        id: '12',
        nombre: 'Lirio',
        categoria: 'Flores',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '10 min',
        colorFondoTarjeta: const Color(0xFFFFF8E1),
        pasos: _pasosLirio(),
      ),
      Origami(
        id: '13',
        nombre: 'Cubo Sonobe',
        categoria: 'Figuras',
        dificultad: 'Medio',
        tipo: 'Modular',
        tiempoEstimado: '25 min',
        colorFondoTarjeta: const Color(0xFFE8F5E0),
        pasos: _pasosCubo(),
      ),
      Origami(
        id: '14',
        nombre: 'Kusudama',
        categoria: 'Flores',
        dificultad: 'Difícil',
        tipo: 'Modular',
        tiempoEstimado: '40 min',
        colorFondoTarjeta: const Color(0xFFFFF3E0),
        pasos: _pasosKusudama(),
      ),
    ];
  }
}