import 'dart:isolate';

import '../../../../core/formats/formato_libro.dart';

/// Opciones del escáner, configurables en Ajustes.
class ConfigEscaneo {
  const ConfigEscaneo({
    this.excluirOcultas = true,
    this.excluirNomedia = true,
    this.excluirAndroid = true,
    this.ignorarTxtPequenos = true,
  });

  /// Los `.txt` más pequeños suelen ser registros o restos de otras apps.
  static const tamanoMinimoTxt = 2 * 1024;

  /// Salta carpetas y archivos cuyo nombre empieza por punto.
  final bool excluirOcultas;

  /// Salta carpetas que contienen un archivo `.nomedia`.
  final bool excluirNomedia;

  /// Salta `Android/data` y `Android/obb`.
  final bool excluirAndroid;

  /// Ignora los `.txt` de menos de [tamanoMinimoTxt] bytes.
  final bool ignorarTxtPequenos;

  ConfigEscaneo copiarCon({
    bool? excluirOcultas,
    bool? excluirNomedia,
    bool? excluirAndroid,
    bool? ignorarTxtPequenos,
  }) {
    return ConfigEscaneo(
      excluirOcultas: excluirOcultas ?? this.excluirOcultas,
      excluirNomedia: excluirNomedia ?? this.excluirNomedia,
      excluirAndroid: excluirAndroid ?? this.excluirAndroid,
      ignorarTxtPequenos: ignorarTxtPequenos ?? this.ignorarTxtPequenos,
    );
  }
}

/// Tamaño y fecha de modificación (ms) de un archivo ya registrado.
typedef HuellaArchivo = (int tamano, int modificadoMs);

/// Todo lo que el Isolate necesita para escanear.
class PeticionEscaneo {
  const PeticionEscaneo({
    required this.puerto,
    required this.raices,
    required this.config,
    required this.conocidos,
    this.noDisponibles = const {},
    required this.directorioPortadas,
  });

  /// Por aquí el Isolate envía los [MensajeEscaneo].
  final SendPort puerto;

  final List<String> raices;
  final ConfigEscaneo config;

  /// Archivos ya guardados, por ruta. Si la huella coincide no se reprocesan.
  final Map<String, HuellaArchivo> conocidos;

  /// Rutas de [conocidos] marcadas como no disponibles en un escaneo anterior.
  final Set<String> noDisponibles;

  final String directorioPortadas;
}

/// Libro nuevo o modificado, listo para guardar.
class ArchivoEscaneado {
  const ArchivoEscaneado({
    required this.ruta,
    required this.carpeta,
    required this.nombreArchivo,
    required this.formato,
    required this.tamano,
    required this.modificadoMs,
    required this.hashParcial,
    required this.titulo,
    required this.autor,
    required this.rutaPortada,
    required this.portadaPendiente,
  });

  final String ruta;
  final String carpeta;
  final String nombreArchivo;
  final FormatoLibro formato;
  final int tamano;
  final int modificadoMs;
  final String hashParcial;
  final String titulo;
  final String? autor;
  final String? rutaPortada;
  final bool portadaPendiente;
}

/// Mensajes que el Isolate de escaneo envía al hilo principal.
sealed class MensajeEscaneo {
  const MensajeEscaneo();
}

class ProgresoEscaneo extends MensajeEscaneo {
  const ProgresoEscaneo({
    required this.carpeta,
    required this.archivosRevisados,
    required this.librosEncontrados,
  });

  final String carpeta;
  final int archivosRevisados;
  final int librosEncontrados;
}

class LoteEscaneado extends MensajeEscaneo {
  const LoteEscaneado(this.archivos);

  final List<ArchivoEscaneado> archivos;
}

class FinEscaneo extends MensajeEscaneo {
  const FinEscaneo({
    required this.rutasDesaparecidas,
    this.rutasReaparecidas = const [],
    required this.archivosRevisados,
    required this.librosEncontrados,
    required this.nuevosOModificados,
  });

  /// Libros registrados que ya no existen o han quedado excluidos, y que
  /// hasta ahora estaban disponibles. Se marcan como no disponibles.
  final List<String> rutasDesaparecidas;

  /// Libros marcados como no disponibles que vuelven a estar en su ruta.
  final List<String> rutasReaparecidas;

  final int archivosRevisados;
  final int librosEncontrados;
  final int nuevosOModificados;
}

class ErrorEscaneo extends MensajeEscaneo {
  const ErrorEscaneo(this.mensaje);

  final String mensaje;
}
