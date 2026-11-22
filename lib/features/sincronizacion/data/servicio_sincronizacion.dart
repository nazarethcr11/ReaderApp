import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/preferencias_repository.dart';
import '../../respaldo/data/respaldo_repository.dart';
import '../../respaldo/domain/respaldo.dart';
import '../domain/sincronizacion.dart';
import 'almacen_nube.dart';
import 'nube_firestore.dart';

/// Resultado de una sincronización: libros del dispositivo que cambiaron
/// con datos de la nube y libros subidos.
typedef ResumenSincronizacion = ({int recibidos, int enviados});

/// Se vuelven a leer los cambios de este último margen por si alguna
/// escritura con una hora del servidor anterior tardó en verse. Leer de
/// más no cambia nada: combinar es idempotente.
const _margenLecturaMs = 60 * 1000;

/// Sincroniza los datos del dispositivo con los de una cuenta:
///
/// 1. Baja lo que cambió en la nube desde la última vez y lo combina con lo
///    local (en un empate gana la nube). Los libros que no están en este
///    dispositivo quedan como datos pendientes, igual que al importar.
/// 2. Sube los libros cuya huella no coincide con la última vista en la
///    nube (cambiados aquí), cada uno combinado en una transacción con lo
///    que haya en ese momento. Si la nube tenía algo más nuevo, se aplica.
///
/// Si se corta a medias, la siguiente vez se repite lo que faltó.
class Sincronizador {
  Sincronizador(this._repositorio, this._preferencias);

  final RespaldoRepository _repositorio;
  final PreferenciasRepository _preferencias;

  Future<ResumenSincronizacion> sincronizar(
    AlmacenNube nube,
    String uid,
  ) async {
    // Otra cuenta: lo visto en la nube de la anterior no vale.
    if (await _preferencias.leer(ClavesPreferencias.sincUid) != uid) {
      await olvidarEstado();
      await _preferencias.guardar(ClavesPreferencias.sincUid, uid);
    }
    final huellas = await _leerHuellas();
    var huellaCatalogoNube = await _preferencias.leer(
      ClavesPreferencias.sincHuellaCatalogo,
    );
    final desde =
        int.tryParse(
          await _preferencias.leer(ClavesPreferencias.sincServidorMs) ?? '',
        ) ??
        0;

    // 1. Bajar.
    final cambios = await nube.leerCambios(
      desdeMs: desde == 0 ? 0 : max(0, desde - _margenLecturaMs),
    );
    final catalogoNube = cambios.catalogo;
    var recibidos = 0;
    if (cambios.libros.isNotEmpty || catalogoNube != null) {
      final resumen = await _repositorio.importar(
        _respaldoCon(cambios.libros, catalogoNube),
        conAjustes: false,
        empateGanaEntrante: true,
      );
      recibidos = resumen.actualizados;
    }
    for (final libro in cambios.libros) {
      huellas[libro.hash] = huellaLibro(libro);
    }
    if (catalogoNube != null) huellaCatalogoNube = huellaCatalogo(catalogoNube);
    await _guardarEstado(
      huellas,
      huellaCatalogoNube,
      servidorMs: max(desde, cambios.servidorMs),
    );

    // 2. Subir.
    final locales = await _repositorio.datosParaSincronizar();
    final conPortadaPropia = await _repositorio.hashesConPortada();
    var enviados = 0;
    final devueltos = <LibroRespaldo>[];
    for (final libro in locales.libros) {
      final huella = huellaLibro(libro);
      if (huella == huellas[libro.hash]) continue;
      // Un libro sin nada del usuario solo se sube si ya estaba en la nube.
      if (!huellas.containsKey(libro.hash) &&
          !tieneDatosDelUsuario(libro) &&
          !conPortadaPropia.contains(libro.hash)) {
        continue;
      }
      // Las portadas de los libros del dispositivo no se leen al comparar.
      final completo = libro.campos[CamposLibro.portada] != null
          ? libro
          : conPortada(libro, await _repositorio.portadaDe(libro.hash));
      final enNube = await nube.subirLibro(completo, locales.borrados);
      final huellaNube = huellaLibro(enNube);
      huellas[libro.hash] = huellaNube;
      enviados++;
      if (huellaNube != huella) devueltos.add(enNube);
    }
    Respaldo? catalogoDevuelto;
    final catalogoLocal = catalogoDe(locales);
    final huellaLocal = huellaCatalogo(catalogoLocal);
    if (huellaLocal != huellaCatalogoNube) {
      final enNube = await nube.subirCatalogo(catalogoLocal);
      huellaCatalogoNube = huellaCatalogo(enNube);
      if (huellaCatalogoNube != huellaLocal) catalogoDevuelto = enNube;
    }
    // Lo que la nube tenía más nuevo que lo subido.
    if (devueltos.isNotEmpty || catalogoDevuelto != null) {
      await _repositorio.importar(
        _respaldoCon(devueltos, catalogoDevuelto),
        conAjustes: false,
        empateGanaEntrante: true,
      );
    }
    await _guardarEstado(huellas, huellaCatalogoNube);
    await _preferencias.guardar(
      ClavesPreferencias.sincUltimaMs,
      '${DateTime.now().millisecondsSinceEpoch}',
    );
    return (recibidos: recibidos, enviados: enviados);
  }

  /// Borra lo recordado de la nube (al cerrar sesión o cambiar de cuenta).
  /// Los datos del dispositivo no se tocan.
  Future<void> olvidarEstado() async {
    for (final clave in ClavesPreferencias.todasSincronizacion) {
      await _preferencias.borrar(clave);
    }
  }

  static Respaldo _respaldoCon(
    List<LibroRespaldo> libros,
    Respaldo? catalogo,
  ) => Respaldo(
    creadoMs: DateTime.now().millisecondsSinceEpoch,
    libros: libros,
    colecciones: catalogo?.colecciones ?? const [],
    categorias: catalogo?.categorias ?? const [],
    metas: catalogo?.metas ?? const [],
    borrados: catalogo?.borrados ?? const {},
    ajustes: const {},
  );

  Future<Map<String, String>> _leerHuellas() async {
    final texto = await _preferencias.leer(ClavesPreferencias.sincHuellas);
    if (texto == null) return {};
    try {
      return (jsonDecode(texto) as Map).cast<String, String>();
    } on Object {
      // Dañado: se vuelve a comparar todo (como mucho, se sube de más).
      return {};
    }
  }

  Future<void> _guardarEstado(
    Map<String, String> huellas,
    String? huellaCatalogo, {
    int? servidorMs,
  }) async {
    await _preferencias.guardar(
      ClavesPreferencias.sincHuellas,
      jsonEncode(huellas),
    );
    if (huellaCatalogo != null) {
      await _preferencias.guardar(
        ClavesPreferencias.sincHuellaCatalogo,
        huellaCatalogo,
      );
    }
    if (servidorMs != null) {
      await _preferencias.guardar(
        ClavesPreferencias.sincServidorMs,
        '$servidorMs',
      );
    }
  }
}

final sincronizadorProvider = Provider<Sincronizador>(
  (ref) => Sincronizador(
    ref.watch(respaldoRepositoryProvider),
    ref.watch(preferenciasRepositoryProvider),
  ),
);

/// Los datos en la nube de la cuenta [uid]. Solo se crea con Firebase ya
/// iniciado (hay sesión).
final almacenNubeProvider = Provider.family<AlmacenNube, String>(
  (ref, uid) => NubeFirestore(FirebaseFirestore.instance, uid),
);
