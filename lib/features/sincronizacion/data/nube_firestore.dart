import 'dart:convert';
import 'dart:isolate';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../respaldo/domain/respaldo.dart';
import '../domain/sincronizacion.dart';
import 'almacen_nube.dart';

/// Datos de un usuario en Firestore:
///
/// - `usuarios/{uid}/libros/{hash}`: un documento por libro.
/// - `usuarios/{uid}/datos/catalogo`: colecciones, categorías, metas y
///   borrados.
///
/// Cada documento guarda `datos` (el JSON del formato de la copia de
/// seguridad, como texto) y `servidor` (la hora del servidor de la última
/// escritura, para leer solo lo que cambió). Las reglas de seguridad
/// (`firestore.rules`) solo dejan a cada usuario leer y escribir lo suyo.
class NubeFirestore implements AlmacenNube {
  NubeFirestore(this._firestore, this.uid);

  final FirebaseFirestore _firestore;
  final String uid;

  /// Versión del contenido de `datos` (la de la copia de seguridad).
  static const _formato = formatoRespaldo;

  DocumentReference<Map<String, Object?>> get _usuario =>
      _firestore.collection('usuarios').doc(uid);

  CollectionReference<Map<String, Object?>> get _libros =>
      _usuario.collection('libros');

  DocumentReference<Map<String, Object?>> get _catalogo =>
      _usuario.collection('datos').doc('catalogo');

  @override
  Future<CambiosNube> leerCambios({required int desdeMs}) => _traducir(
    () async {
      // Siempre del servidor: la caché local de Firestore está desactivada
      // (los datos ya viven en la base de la app).
      const servidor = GetOptions(source: Source.server);
      final consulta = await _libros
          .where(
            'servidor',
            isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(desdeMs),
          )
          .get(servidor);
      final catalogo = await _catalogo.get(servidor);

      var maximo = desdeMs;
      final textos = <String>[];
      for (final doc in consulta.docs) {
        final hora = doc.data()['servidor'];
        if (hora is Timestamp && hora.millisecondsSinceEpoch > maximo) {
          maximo = hora.millisecondsSinceEpoch;
        }
        final datos = doc.data()['datos'];
        if (datos is String) textos.add(datos);
      }
      final datosCatalogo = catalogo.data()?['datos'];
      return CambiosNube(
        libros: await _leerLibrosEnSegundoPlano(textos),
        catalogo: datosCatalogo is String ? _leerCatalogo(datosCatalogo) : null,
        servidorMs: maximo,
      );
    },
  );

  @override
  Future<LibroRespaldo> subirLibro(
    LibroRespaldo local,
    MapaBorrados borrados,
  ) => _traducir(
    () => _firestore.runTransaction((tx) async {
      final ref = _libros.doc(local.hash);
      final actual = await tx.get(ref);
      final texto = actual.data()?['datos'];
      final enNube = texto is String ? _leerLibro(texto) : null;
      // Ilegible (quizá de una versión más nueva): no se pisa.
      if (texto is String && enNube == null) return paraLaNube(local);
      final resultado = combinarParaSubir(enNube, local, borrados);
      // Si la nube ya tenía esto, no se escribe (ahorra escrituras).
      if (enNube == null || huellaLibro(enNube) != huellaLibro(resultado)) {
        tx.set(ref, {
          'datos': jsonEncode(resultado.toJson()),
          'titulo': resultado.titulo,
          'formato': _formato,
          'servidor': FieldValue.serverTimestamp(),
        });
      }
      return resultado;
    }),
  );

  @override
  Future<Respaldo> subirCatalogo(Respaldo local) => _traducir(
    () => _firestore.runTransaction((tx) async {
      final actual = await tx.get(_catalogo);
      final texto = actual.data()?['datos'];
      final enNube = texto is String ? _leerCatalogo(texto) : null;
      if (texto is String && enNube == null) return catalogoDe(local);
      final resultado = enNube == null
          ? catalogoDe(local)
          : combinarCatalogos(enNube, local);
      if (enNube == null ||
          huellaCatalogo(enNube) != huellaCatalogo(resultado)) {
        tx.set(_catalogo, {
          'datos': jsonEncode(resultado.toJson()),
          'formato': _formato,
          'servidor': FieldValue.serverTimestamp(),
        });
      }
      return resultado;
    }),
  );

  /// Convierte los fallos de red de Firestore en [SinConexionNube].
  static Future<T> _traducir<T>(Future<T> Function() operacion) async {
    try {
      return await operacion();
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw const SinConexionNube();
      }
      rethrow;
    }
  }

  static LibroRespaldo? _leerLibro(String texto) {
    try {
      return LibroRespaldo.fromJson(
        (jsonDecode(texto) as Map).cast<String, Object?>(),
      );
    } on Object catch (e) {
      // Un documento ilegible (o de una versión futura) no detiene el resto.
      debugPrint('Sincronización: libro ilegible en la nube: $e');
      return null;
    }
  }

  static Respaldo? _leerCatalogo(String texto) {
    try {
      return Respaldo.fromJson({
        ...(jsonDecode(texto) as Map).cast<String, Object?>(),
        'app': 'MiLector',
      });
    } on Object catch (e) {
      debugPrint('Sincronización: catálogo ilegible en la nube: $e');
      return null;
    }
  }
}

/// La primera sincronización de un dispositivo puede traer muchos libros
/// con portada: se leen en otro isolate. La función es de nivel superior
/// para que el cierre no arrastre nada del llamador.
Future<List<LibroRespaldo>> _leerLibrosEnSegundoPlano(List<String> textos) {
  if (textos.isEmpty) return Future.value(const []);
  return Isolate.run(
    () => [for (final t in textos) ?NubeFirestore._leerLibro(t)],
  );
}
