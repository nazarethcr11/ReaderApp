import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/plataforma_android.dart';
import '../../library/data/biblioteca_repository.dart';
import '../../library/data/escaner/escaner_isolate.dart';
import '../../library/data/escaner/modelos_escaneo.dart';
import '../domain/traduccion.dart';

/// Guarda los libros traducidos en una carpeta pública (la recorre el escáner
/// como cualquier otra) y los registra enseguida en la biblioteca.
class ImportadorTraduccion {
  ImportadorTraduccion({
    required this.biblioteca,
    required this.almacenamiento,
    this.describir = describirEnSegundoPlano,
  });

  final BibliotecaRepository biblioteca;
  final Future<InfoAlmacenamiento> Function() almacenamiento;

  /// [describirArchivo] en otro isolate; los tests lo hacen en el mismo.
  final Future<ArchivoEscaneado?> Function(String ruta, String portadas)
  describir;

  /// Carpeta de las traducciones, dentro del almacenamiento interno.
  static const carpeta = 'Documents/MiLector/Traducciones';

  static String tituloTraducido(String original) => '$original (ES)';

  /// [titulo] sin los caracteres que no admite un nombre de archivo, como
  /// mucho 120.
  static String nombreArchivo(String titulo) {
    final limpio = titulo
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final corto = limpio.length > 120
        ? limpio.substring(0, 120).trim()
        : limpio;
    return corto.isEmpty ? 'Libro traducido' : corto;
  }

  /// Archivo para la traducción de [tituloOriginal] que todavía no existe:
  /// "Título (ES).epub", "Título (ES) 2.epub"…
  Future<File> archivoNuevo(String tituloOriginal) async {
    final info = await almacenamiento();
    final directorio = Directory('${info.raices.first}/$carpeta');
    await directorio.create(recursive: true);
    final base = nombreArchivo(tituloTraducido(tituloOriginal));
    var archivo = File('${directorio.path}/$base.epub');
    for (var n = 2; await archivo.exists(); n++) {
      archivo = File('${directorio.path}/$base $n.epub');
    }
    return archivo;
  }

  /// Registra [archivo] (ya completo) como libro con el título
  /// "[tituloOriginal] (ES)" y devuelve su id. Si el escáner se adelantó y ya
  /// estaba, solo le pone el título.
  Future<int> registrar(File archivo, String tituloOriginal) async {
    var libro = await biblioteca.libroPorRuta(archivo.path);
    if (libro == null) {
      final info = await almacenamiento();
      final portadas = '${info.directorioDatos}/portadas';
      await Directory(portadas).create(recursive: true);
      final escaneado = await describir(archivo.path, portadas);
      if (escaneado == null) {
        throw const ErrorTraduccion(
          'EPUB_INVALID',
          'El libro traducido llegó dañado. Vuelve a intentarlo.',
        );
      }
      await biblioteca.guardarEscaneados([escaneado]);
      libro = await biblioteca.libroPorRuta(archivo.path);
      if (libro == null) throw StateError('No se registró ${archivo.path}');
    }
    if (libro.tituloPersonalizado == null) {
      await biblioteca.guardarPersonalizacion(
        libro.id,
        titulo: Value(tituloTraducido(tituloOriginal)),
      );
    }
    return libro.id;
  }
}

/// [describirArchivo] en otro isolate: leer los metadatos y la portada de un
/// EPUB grande tarda. El cierre se crea en esta función de nivel superior
/// para no arrastrar ningún objeto al isolate.
Future<ArchivoEscaneado?> describirEnSegundoPlano(
  String ruta,
  String directorioPortadas,
) => Isolate.run(
  () => describirArchivo(File(ruta), directorioPortadas: directorioPortadas),
);

final importadorTraduccionProvider = Provider<ImportadorTraduccion>(
  (ref) => ImportadorTraduccion(
    biblioteca: ref.watch(bibliotecaRepositoryProvider),
    almacenamiento: () => ref.read(plataformaProvider).infoAlmacenamiento(),
  ),
);
