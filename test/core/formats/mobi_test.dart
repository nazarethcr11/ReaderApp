import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:book_reader/core/formats/mobi.dart';
import 'package:flutter_test/flutter_test.dart';

void ponerU16(Uint8List b, int i, int v) =>
    ByteData.sublistView(b).setUint16(i, v);

void ponerU32(Uint8List b, int i, int v) =>
    ByteData.sublistView(b).setUint32(i, v);

/// Construye un MOBI mínimo: cabecera PalmDB, registro 0 (PalmDOC + MOBI +
/// EXTH + nombre completo), un registro de texto y un registro de imagen.
Uint8List crearMobi({
  int cifrado = 0,
  String? autor,
  String? tituloExth,
  String nombreCompleto = 'Nombre completo',
  List<int>? portada,
}) {
  final exth = BytesBuilder();
  void entrada(int tipo, List<int> datos) {
    final cabecera = Uint8List(8);
    ponerU32(cabecera, 0, tipo);
    ponerU32(cabecera, 4, 8 + datos.length);
    exth
      ..add(cabecera)
      ..add(datos);
  }

  var entradas = 0;
  if (autor != null) {
    entrada(100, utf8.encode(autor));
    entradas++;
  }
  if (tituloExth != null) {
    entrada(503, utf8.encode(tituloExth));
    entradas++;
  }
  if (portada != null) {
    entrada(201, [0, 0, 0, 0]); // Primera imagen.
    entradas++;
  }
  final cuerpoExth = exth.toBytes();
  final bloqueExth = Uint8List(12 + cuerpoExth.length)
    ..setAll(0, 'EXTH'.codeUnits)
    ..setAll(12, cuerpoExth);
  ponerU32(bloqueExth, 4, bloqueExth.length);
  ponerU32(bloqueExth, 8, entradas);

  const largoMobi = 232;
  final nombre = utf8.encode(nombreCompleto);
  final inicioNombre = 16 + largoMobi + bloqueExth.length;
  final r0 = Uint8List(inicioNombre + nombre.length)
    ..setAll(16, 'MOBI'.codeUnits)
    ..setAll(16 + largoMobi, bloqueExth)
    ..setAll(inicioNombre, nombre);
  ponerU16(r0, 12, cifrado);
  ponerU32(r0, 20, largoMobi);
  ponerU32(r0, 28, 65001); // UTF-8.
  ponerU32(r0, 84, inicioNombre);
  ponerU32(r0, 88, nombre.length);
  ponerU32(r0, 108, 2); // La primera imagen es el registro 2.
  ponerU32(r0, 128, 0x40); // Tiene EXTH.

  final registros = [
    r0,
    Uint8List.fromList(utf8.encode('Texto del libro')),
    Uint8List.fromList(portada ?? [0]),
  ];
  final cabecera = Uint8List(78 + registros.length * 8)
    ..setAll(60, 'BOOKMOBI'.codeUnits);
  ponerU16(cabecera, 76, registros.length);
  var desplazamiento = cabecera.length;
  final archivo = BytesBuilder();
  for (var i = 0; i < registros.length; i++) {
    ponerU32(cabecera, 78 + i * 8, desplazamiento);
    desplazamiento += registros[i].length;
  }
  archivo.add(cabecera);
  registros.forEach(archivo.add);
  return archivo.toBytes();
}

void main() {
  late Directory carpeta;
  var contador = 0;

  String guardar(List<int> bytes) {
    final archivo = File('${carpeta.path}/libro${contador++}.mobi')
      ..writeAsBytesSync(bytes);
    return archivo.path;
  }

  setUp(() => carpeta = Directory.systemTemp.createTempSync('mobi_test'));
  tearDown(() => carpeta.deleteSync(recursive: true));

  test('lee título, autor y portada del bloque EXTH', () {
    final info = leerInfoMobi(
      guardar(
        crearMobi(
          autor: 'Emilia Pardo Bazán',
          tituloExth: 'Los pazos de Ulloa',
          portada: [1, 2, 3, 4, 5],
        ),
      ),
    )!;

    expect(info.titulo, 'Los pazos de Ulloa');
    expect(info.autor, 'Emilia Pardo Bazán');
    expect(info.portada, [1, 2, 3, 4, 5]);
    expect(info.tieneDrm, isFalse);
  });

  test('sin título en EXTH usa el nombre completo', () {
    final info = leerInfoMobi(
      guardar(crearMobi(nombreCompleto: 'La Regenta')),
    )!;

    expect(info.titulo, 'La Regenta');
    expect(info.autor, isNull);
    expect(info.portada, isNull);
  });

  test('detecta el DRM pero sigue leyendo los metadatos', () {
    final info = leerInfoMobi(
      guardar(crearMobi(cifrado: 2, tituloExth: 'Libro protegido')),
    )!;

    expect(info.tieneDrm, isTrue);
    expect(info.titulo, 'Libro protegido');
  });

  test('devuelve null si el archivo no es MOBI o está truncado', () {
    expect(leerInfoMobi(guardar(utf8.encode('esto no es un libro'))), isNull);
    expect(leerInfoMobi(guardar(crearMobi().sublist(0, 100))), isNull);
    expect(leerInfoMobi('${carpeta.path}/no_existe.mobi'), isNull);
  });
}
