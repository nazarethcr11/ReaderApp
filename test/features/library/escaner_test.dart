import 'dart:io';
import 'dart:isolate';

import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/library/data/escaner/escaner_isolate.dart';
import 'package:book_reader/features/library/data/escaner/modelos_escaneo.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contenido mínimo que pasa por ZIP (firma + relleno).
final zip = [0x50, 0x4B, 0x03, 0x04, ...List.filled(200, 0)];

void main() {
  late Directory raiz;

  void crear(String ruta, List<int> bytes) {
    File('${raiz.path}/$ruta')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }

  /// Ejecuta el escáner (en este mismo hilo) y recoge lo que envía.
  Future<(List<ArchivoEscaneado>, FinEscaneo)> escanear({
    ConfigEscaneo config = const ConfigEscaneo(),
    Map<String, HuellaArchivo> conocidos = const {},
  }) async {
    final puerto = ReceivePort();
    ejecutarEscaneo(
      PeticionEscaneo(
        puerto: puerto.sendPort,
        raices: [raiz.path],
        config: config,
        conocidos: conocidos,
        directorioPortadas: '${raiz.path}/.portadas',
      ),
    );
    final encontrados = <ArchivoEscaneado>[];
    FinEscaneo? fin;
    await for (final mensaje in puerto) {
      if (mensaje is LoteEscaneado) encontrados.addAll(mensaje.archivos);
      if (mensaje is ErrorEscaneo) fail(mensaje.mensaje);
      if (mensaje is FinEscaneo) {
        fin = mensaje;
        puerto.close();
      }
    }
    return (encontrados, fin!);
  }

  Set<String> nombres(List<ArchivoEscaneado> archivos) => {
    for (final a in archivos) a.nombreArchivo,
  };

  setUp(() {
    raiz = Directory.systemTemp.createTempSync('escaner_test');
    crear('libro.epub', zip);
    crear('MAYUS.EPUB', [...zip, 1]);
    crear('sub/copia.epub', zip);
    crear('notas.txt', List.filled(3000, 0x61));
    crear('pequeno.txt', List.filled(10, 0x61));
    crear('falso.pdf', 'esto no es un PDF'.codeUnits);
    crear('foto.jpg', [1, 2, 3]);
    crear('.oculta/escondido.epub', zip);
    crear('privado/.nomedia', []);
    crear('privado/secreto.epub', zip);
  });

  tearDown(() => raiz.deleteSync(recursive: true));

  test('encuentra los libros válidos y aplica las exclusiones', () async {
    final (encontrados, fin) = await escanear();

    expect(nombres(encontrados), {
      'libro.epub',
      'MAYUS.EPUB',
      'copia.epub',
      'notas.txt',
    });
    expect(fin.librosEncontrados, 4);
    expect(fin.nuevosOModificados, 4);
    expect(
      encontrados.firstWhere((a) => a.nombreArchivo == 'MAYUS.EPUB').formato,
      FormatoLibro.epub,
    );
    // Sin metadatos legibles, el título es el nombre sin extensión.
    expect(
      encontrados.firstWhere((a) => a.nombreArchivo == 'libro.epub').titulo,
      'libro',
    );
  });

  test('con las exclusiones desactivadas aparecen los ocultos', () async {
    final (encontrados, _) = await escanear(
      config: const ConfigEscaneo(
        excluirOcultas: false,
        excluirNomedia: false,
        ignorarTxtPequenos: false,
      ),
    );

    expect(
      nombres(encontrados),
      containsAll(['escondido.epub', 'secreto.epub', 'pequeno.txt']),
    );
    // El contenido sigue validándose: el PDF falso nunca entra.
    expect(nombres(encontrados), isNot(contains('falso.pdf')));
  });

  test('dos archivos idénticos comparten hash parcial', () async {
    final (encontrados, _) = await escanear();
    String hash(String nombre) =>
        encontrados.firstWhere((a) => a.nombreArchivo == nombre).hashParcial;

    expect(hash('copia.epub'), hash('libro.epub'));
    expect(hash('MAYUS.EPUB'), isNot(hash('libro.epub')));
  });

  test(
    'el segundo escaneo solo procesa lo nuevo y detecta lo borrado',
    () async {
      final (primero, _) = await escanear();
      final conocidos = {
        for (final a in primero) a.ruta: (a.tamano, a.modificadoMs),
      };

      final (sinCambios, fin) = await escanear(conocidos: conocidos);
      expect(sinCambios, isEmpty);
      expect(fin.librosEncontrados, 4);
      expect(fin.nuevosOModificados, 0);
      expect(fin.rutasDesaparecidas, isEmpty);

      final borrado = primero.firstWhere((a) => a.nombreArchivo == 'notas.txt');
      File(borrado.ruta).deleteSync();
      crear('nuevo.epub', [...zip, 2, 3]);

      final (nuevos, fin2) = await escanear(conocidos: conocidos);
      expect(nombres(nuevos), {'nuevo.epub'});
      expect(fin2.rutasDesaparecidas, [borrado.ruta]);
    },
  );
}
