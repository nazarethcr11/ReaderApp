import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sincronizacion/data/cuenta.dart';
import '../domain/traduccion.dart';

/// Lo que la traducción necesita de Firebase. Es una interfaz para poder
/// sustituirla en los tests por una nube en memoria.
abstract interface class NubeTraduccion {
  /// Usuario con sesión iniciada, o null.
  Future<String?> uid();

  /// ID token de Firebase para la API. Lanza [ErrorTraduccion].
  Future<String> token();

  /// Sube [archivo] a [ruta] de Storage. [alProgresar] recibe de 0 a 1.
  /// Lanza [ErrorTraduccion].
  Future<void> subir(
    File archivo,
    String ruta, {
    void Function(double fraccion)? alProgresar,
  });

  /// Borra [ruta] de Storage. No falla si ya no existe.
  Future<void> borrar(String ruta);

  /// Descarga [ruta] de Storage en [destino]. Lanza [ErrorTraduccion].
  Future<void> descargar(String ruta, File destino);

  /// El documento `jobs/{jobId}` y sus cambios. Los errores llegan como
  /// [ErrorTraduccion].
  Stream<TrabajoTraduccion> observar(String jobId);
}

/// [NubeTraduccion] con Firebase. Firebase se inicia al primer uso, igual que
/// en la sincronización.
class NubeTraduccionFirebase implements NubeTraduccion {
  @override
  Future<String?> uid() async {
    await asegurarFirebase();
    return FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Future<String> token() async {
    await asegurarFirebase();
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) throw ErrorTraduccion.sinSesion;
    try {
      final token = await usuario.getIdToken();
      if (token == null) throw ErrorTraduccion.sinSesion;
      return token;
    } on FirebaseAuthException catch (e) {
      throw e.code == 'network-request-failed'
          ? ErrorTraduccion.sinRed
          : ErrorTraduccion.sinSesion;
    }
  }

  @override
  Future<void> subir(
    File archivo,
    String ruta, {
    void Function(double fraccion)? alProgresar,
  }) async {
    await asegurarFirebase();
    final tarea = FirebaseStorage.instance
        .ref(ruta)
        .putFile(
          archivo,
          SettableMetadata(contentType: 'application/epub+zip'),
        );
    final avisos = tarea.snapshotEvents.listen(
      (estado) {
        if (estado.totalBytes > 0) {
          alProgresar?.call(estado.bytesTransferred / estado.totalBytes);
        }
      },
      onError: (Object _) {}, // El error llega por `await tarea`.
    );
    try {
      await tarea;
    } on FirebaseException catch (e) {
      throw _deStorage(e);
    } finally {
      await avisos.cancel();
    }
  }

  @override
  Future<void> borrar(String ruta) async {
    try {
      await asegurarFirebase();
      await FirebaseStorage.instance.ref(ruta).delete();
    } on FirebaseException {
      // Ya no existe o sin red: es solo limpieza.
    }
  }

  @override
  Future<void> descargar(String ruta, File destino) async {
    await asegurarFirebase();
    try {
      await FirebaseStorage.instance.ref(ruta).writeToFile(destino);
    } on FirebaseException catch (e) {
      throw _deStorage(e);
    }
  }

  @override
  Stream<TrabajoTraduccion> observar(String jobId) async* {
    await asegurarFirebase();
    final documentos = FirebaseFirestore.instance
        .doc('jobs/$jobId')
        .snapshots()
        .handleError((Object e) {
          throw e is FirebaseException
              ? _deFirestore(e)
              : const ErrorTraduccion(
                  'JOB_NOT_FOUND',
                  'Error al seguir la traducción.',
                );
        });
    await for (final documento in documentos) {
      // Una lectura vacía "de la caché" (red lenta) no prueba nada: se espera
      // a la del servidor.
      final trabajo = interpretarLectura(
        documento.id,
        documento.data(),
        deCache: documento.metadata.isFromCache,
      );
      if (trabajo != null) yield trabajo;
    }
  }

  static ErrorTraduccion _deStorage(FirebaseException e) => switch (e.code) {
    'retry-limit-exceeded' || 'unknown' || 'canceled' => ErrorTraduccion.sinRed,
    'unauthenticated' => ErrorTraduccion.sinSesion,
    // storage.rules: solo EPUB de hasta 100 MB en la carpeta propia.
    'unauthorized' => const ErrorTraduccion(
      'NO_AUTORIZADO',
      'El servidor rechazó el archivo: solo acepta EPUB de hasta 100 MB.',
    ),
    'object-not-found' => const ErrorTraduccion(
      'FILE_NOT_FOUND',
      'El libro traducido ya no está en el servidor.',
    ),
    'quota-exceeded' => const ErrorTraduccion(
      'CUOTA_STORAGE',
      'Se llenó el espacio del servidor. Inténtalo más tarde.',
    ),
    _ => ErrorTraduccion(
      'STORAGE_${e.code}',
      'No se pudo transferir el libro (${e.code}).',
    ),
  };

  static ErrorTraduccion _deFirestore(FirebaseException e) => switch (e.code) {
    'unavailable' || 'deadline-exceeded' => ErrorTraduccion.sinRed,
    'unauthenticated' => ErrorTraduccion.sinSesion,
    'permission-denied' => const ErrorTraduccion(
      'JOB_NOT_FOUND',
      'Esta traducción no es de la cuenta con la que has iniciado sesión.',
    ),
    _ => ErrorTraduccion(
      'FIRESTORE_${e.code}',
      'No se pudo seguir la traducción (${e.code}).',
    ),
  };
}

final nubeTraduccionProvider = Provider<NubeTraduccion>(
  (ref) => NubeTraduccionFirebase(),
);
