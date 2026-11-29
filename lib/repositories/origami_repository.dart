import 'package:flutter/material.dart';
import '../models/constructor_origami.dart';
import '../models/origawi.dart';

class OrigamiRepository {
  static const String _imgRespaldo = 'assets/images/logo_gato_blanco.png';

  static final List<Offset> _cuadrado = [
    const Offset(-100, -100),
    const Offset(100, -100),
    const Offset(100, 100),
    const Offset(-100, 100),
  ];

  static final List<Offset> _rombo = [
    const Offset(0, -140),
    const Offset(140, 0),
    const Offset(0, 140),
    const Offset(-140, 0),
  ];

  static final List<Offset> _rectangulo = [
    const Offset(-110, -70),
    const Offset(110, -70),
    const Offset(110, 70),
    const Offset(-110, 70),
  ];

  // ---------------- NUEVOS ORIGAMIS ----------------

  List<PasoOrigami> _pasosAvion() {
    final c = ConstructorOrigami(
      hoja: _rectangulo,
      colorFrente: const Color(0xFFE0F2F1),
      colorReverso: const Color(0xFFFFFFFF),
    );
    return [
      c.paso(numero: 1, descripcion: 'Dobla la mitad vertical del papel y desdóblalo.', pliegues: [
        [const Pliegue(Offset(0, -70), Offset(0, 70), lado: Offset(110, -70))]
      ]),
      c.paso(numero: 2, descripcion: 'Desdobla y lleva las puntas superiores hacia la mitad del papel.', pliegues: [
        [const Pliegue(Offset(-110, 0), Offset(0, -70), lado: Offset(-110, -70))],
        [const Pliegue(Offset(0, -70), Offset(110, 0), lado: Offset(110, -70))]
      ]),
      c.paso(numero: 3, descripcion: 'Repite el mismo paso, lleva las astas superiores a la mitad.', pliegues: [
        [const Pliegue(Offset(-110, 20), Offset(0, -20), lado: Offset(-110, -70))],
        [const Pliegue(Offset(0, -20), Offset(110, 20), lado: Offset(110, -70))]
      ]),
      c.paso(numero: 4, descripcion: 'Dobla por la mitad hacia adentro.', pliegues: [
        [const Pliegue(Offset(0, -70), Offset(0, 70), lado: Offset(-110, 0))]
      ]),
      c.paso(numero: 5, descripcion: 'Lleva un ala del papel al borde y repite con la otra.', pliegues: [
        [const Pliegue(Offset(0, -10), Offset(110, 40), lado: Offset(0, 70))],
        [const Pliegue(Offset(0, -10), Offset(-110, 40), lado: Offset(0, 70))]
      ]),
    ];
  }

  List<PasoOrigami> _pasosPerro() {
    final c = ConstructorOrigami(
      hoja: _cuadrado,
      colorFrente: const Color(0xFFFFCC80),
      colorReverso: const Color(0xFFFFF3E0),
    );
    return [
      c.paso(numero: 1, descripcion: 'Haz un doblez en diagonal para marcar el centro.', pliegues: [
        [const Pliegue(Offset(-100, -100), Offset(100, 100), lado: Offset(100, -100))]
      ]),
      c.paso(numero: 2, descripcion: 'Lleva las cuatro esquinas al centro.', pliegues: [
        Pliegue.esquinasAlCentro(_cuadrado, Offset.zero)
      ]),
      c.paso(numero: 3, descripcion: 'Voltea el papel y dobla las esquinas hacia la línea central.', pliegues: [
        [const Pliegue(Offset(0, 0), Offset(-50, 100), lado: Offset(-100, 0))],
        [const Pliegue(Offset(0, 0), Offset(50, 100), lado: Offset(100, 0))]
      ]),
      c.paso(numero: 4, descripcion: 'Dobla la parte superior hacia abajo para formar el hocico.', pliegues: [
        [const Pliegue(Offset(-50, -20), Offset(50, -20), lado: Offset(0, -100))]
      ]),
      c.paso(numero: 5, descripcion: 'Abre la parte superior y aplasta para formar las orejas.', pliegues: [
        [const Pliegue(Offset(-50, 0), Offset(50, 0), lado: Offset(0, -100))]
      ]),
      c.paso(numero: 6, descripcion: 'Dobla la figura por la mitad verticalmente.', pliegues: [
        [const Pliegue(Offset(0, -50), Offset(0, 100), lado: Offset(-100, 0))]
      ]),
      c.paso(numero: 7, descripcion: 'Dobla el hocico y la cola hacia arriba.', pliegues: [
        [const Pliegue(Offset(0, 50), Offset(50, 50), lado: Offset(0, 100))],
        [const Pliegue(Offset(-50, 50), Offset(0, 50), lado: Offset(0, 100))]
      ]),
    ];
  }

  List<PasoOrigami> _pasosPaloma() {
    final c = ConstructorOrigami(
      hoja: _rombo,
      colorFrente: const Color(0xFFCDDC39),
      colorReverso: const Color(0xFFF0F4C3),
    );
    return [
      c.paso(numero: 1, descripcion: 'Dobla el rombo por la mitad hacia abajo.', pliegues: [
        [const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -140))]
      ]),
      c.paso(numero: 2, descripcion: 'Desdobla y dobla por la mitad horizontalmente.', pliegues: [
        [const Pliegue(Offset(0, -140), Offset(0, 140), lado: Offset(140, 0))]
      ]),
      c.paso(numero: 3, descripcion: 'Dobla las puntas superiores hacia el centro.', pliegues: [
        [const Pliegue(Offset(-140, 0), Offset(0, 0), lado: Offset(0, -140))]
      ]),
      c.paso(numero: 4, descripcion: 'Voltea y dobla las esquinas laterales.', pliegues: [
        [const Pliegue(Offset(0, 0), Offset(-70, 70), lado: Offset(-140, 0))]
      ]),
      c.paso(numero: 5, descripcion: 'Abre la base y aplana.', pliegues: [
        [const Pliegue(Offset(-70, 70), Offset(70, 70), lado: Offset(0, 140))]
      ]),
      c.paso(numero: 6, descripcion: 'Dobla la punta inferior hacia arriba.', pliegues: [
        [const Pliegue(Offset(-70, 70), Offset(70, 70), lado: Offset(0, 140))]
      ]),
      c.paso(numero: 7, descripcion: 'Dobla la mitad superior hacia abajo.', pliegues: [
        [const Pliegue(Offset(-140, -70), Offset(140, -70), lado: Offset(0, -140))]
      ]),
      c.paso(numero: 8, descripcion: 'Dobla el cuello y la cola.', pliegues: [
        [const Pliegue(Offset(0, -70), Offset(-70, 0), lado: Offset(0, -140))]
      ]),
      c.paso(numero: 9, descripcion: 'Abre las alas.', pliegues: [
        [const Pliegue(Offset(-70, 0), Offset(-140, 70), lado: Offset(0, 70))]
      ]),
    ];
  }

  List<PasoOrigami> _pasosCubo() {
    final c = ConstructorOrigami(
      hoja: _cuadrado,
      colorFrente: const Color(0xFF4CAF50),
      colorReverso: const Color(0xFF81C784),
    );
    return [
      c.paso(numero: 1, descripcion: 'Dobla el cuadrado a la mitad verticalmente.', pliegues: [
        [const Pliegue(Offset(0, -100), Offset(0, 100), lado: Offset(100, 0))]
      ]),
      c.paso(numero: 2, descripcion: 'Dobla los bordes laterales hacia el centro.', pliegues: [
        [const Pliegue(Offset(-50, -100), Offset(-50, 100), lado: Offset(-100, 0))],
        [const Pliegue(Offset(50, -100), Offset(50, 100), lado: Offset(100, 0))]
      ]),
      c.paso(numero: 3, descripcion: 'Dobla las esquinas superiores e inferiores al centro.', pliegues: [
        [const Pliegue(Offset(-50, -50), Offset(50, -50), lado: Offset(0, -100))],
        [const Pliegue(Offset(-50, 50), Offset(50, 50), lado: Offset(0, 100))]
      ]),
      c.paso(numero: 4, descripcion: 'Dobla las puntas de los lados hacia el centro.', pliegues: [
        [const Pliegue(Offset(-50, -20), Offset(-20, 20), lado: Offset(-50, -100))]
      ]),
      PasoOrigami(
        numeroPaso: 5,
        descripcion: 'Repite los pasos 1 a 4 con 6 papeles diferentes. Luego ensambla las piezas sin usar pegamento.',
        recursoAnimacion: _imgRespaldo,
        piezasRequeridas: 'Se necesitan 6 módulos terminados.',
      ),
    ];
  }

  List<PasoOrigami> _pasosBallena() {
    final c = ConstructorOrigami(
      hoja: _rombo,
      colorFrente: const Color(0xFF1976D2),
      colorReverso: const Color(0xFFE3F2FD),
    );
    return [
      c.paso(numero: 1, descripcion: 'Dobla el rombo por la mitad hacia abajo.', pliegues: [
        [const Pliegue(Offset(-140, 0), Offset(140, 0), lado: Offset(0, -140))]
      ]),
      c.paso(numero: 2, descripcion: 'Dobla las esquinas superiores hacia el centro.', pliegues: [
        [const Pliegue(Offset(0, 0), Offset(-70, 70), lado: Offset(-140, 0))],
        [const Pliegue(Offset(0, 0), Offset(70, 70), lado: Offset(140, 0))]
      ]),
      c.paso(numero: 3, descripcion: 'Dobla la punta inferior hacia arriba.', pliegues: [
        [const Pliegue(Offset(-70, 70), Offset(70, 70), lado: Offset(0, 140))]
      ]),
      c.paso(numero: 4, descripcion: 'Dobla la parte superior hacia abajo.', pliegues: [
        [const Pliegue(Offset(-140, -20), Offset(140, -20), lado: Offset(0, -140))]
      ]),
      c.paso(numero: 5, descripcion: 'Levanta la aleta superior.', pliegues: [
        [const Pliegue(Offset(-70, -20), Offset(0, -20), lado: Offset(0, -70))]
      ]),
      c.paso(numero: 6, descripcion: 'Ajusta las aletas y dobla la cola hacia arriba.', pliegues: [
        [const Pliegue(Offset(70, 70), Offset(140, 0), lado: Offset(140, 70))]
      ]),
    ];
  }

  // ---------------- LISTA PRINCIPAL (SOLO NUEVOS) ----------------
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
        colorFondoTarjeta: const Color(0xFFE0F2F1),
        pasos: _pasosAvion(),
      ),
      Origami(
        id: '2',
        nombre: 'Perro',
        categoria: 'Animales',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '10 min',
        colorFondoTarjeta: const Color(0xFFFFF3E0),
        pasos: _pasosPerro(),
      ),
      Origami(
        id: '3',
        nombre: 'Paloma',
        categoria: 'Animales',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '12 min',
        colorFondoTarjeta: const Color(0xFFF0F4C3),
        pasos: _pasosPaloma(),
      ),
      Origami(
        id: '4',
        nombre: 'Cubo',
        categoria: 'Figuras',
        dificultad: 'Fácil',
        tipo: 'Modular',
        tiempoEstimado: '15 min',
        colorFondoTarjeta: const Color(0xFFE8F5E9),
        pasos: _pasosCubo(),
      ),
      Origami(
        id: '5',
        nombre: 'Ballena',
        categoria: 'Animales',
        dificultad: 'Medio',
        tipo: 'Tradicional',
        tiempoEstimado: '10 min',
        colorFondoTarjeta: const Color(0xFFE3F2FD),
        pasos: _pasosBallena(),
      ),
    ];
  }
}