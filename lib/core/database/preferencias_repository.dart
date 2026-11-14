import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'database_provider.dart';

/// Claves usadas en la tabla de preferencias.
abstract final class ClavesPreferencias {
  static const onboardingCompletado = 'onboarding_completado';
  static const soloCarpetas = 'solo_carpetas';
  static const modoTema = 'modo_tema';

  static const escaneoExcluirOcultas = 'escaneo_excluir_ocultas';
  static const escaneoExcluirNomedia = 'escaneo_excluir_nomedia';
  static const escaneoExcluirAndroid = 'escaneo_excluir_android';
  static const escaneoIgnorarTxtPequenos = 'escaneo_ignorar_txt_pequenos';

  static const bibliotecaVista = 'biblioteca_vista';
  static const bibliotecaOrden = 'biblioteca_orden';

  static const lectorPdfModo = 'lector_pdf_modo';
  static const lectorPdfRecortar = 'lector_pdf_recortar';
  static const lectorTextoModo = 'lector_texto_modo';
  static const lectorTeclasVolumen = 'lector_teclas_volumen';
  static const lectorAjustes = 'lector_ajustes';

  static const seguimientoLeyendoAlAbrir = 'seguimiento_leyendo_al_abrir';

  /// Lo escribe la migración v7 (ver app_database.dart).
  static const avisoColecciones = claveAvisoColecciones;

  /// Datos en línea (Open Library, Google Books).
  static const datosAutoCategorias = 'datos_auto_categorias';
  static const datosSoloWifi = 'datos_solo_wifi';
  static const googleBooksClave = 'google_books_clave';

  /// Ids (JSON) de libros que el autocompletado ya intentó sin éxito.
  static const datosIntentados = 'datos_auto_intentados';
}

/// Lectura y escritura de ajustes clave-valor.
class PreferenciasRepository {
  PreferenciasRepository(this._db);

  final AppDatabase _db;

  Future<String?> leer(String clave) async {
    final consulta = _db.select(_db.preferencias)
      ..where((p) => p.clave.equals(clave));
    final fila = await consulta.getSingleOrNull();
    return fila?.valor;
  }

  Future<bool> leerBool(String clave) async => await leer(clave) == 'true';

  Future<void> guardar(String clave, String valor) {
    return _db
        .into(_db.preferencias)
        .insertOnConflictUpdate(
          PreferenciasCompanion.insert(clave: clave, valor: valor),
        );
  }

  Future<void> guardarBool(String clave, bool valor) =>
      guardar(clave, valor.toString());

  Future<void> borrar(String clave) {
    return (_db.delete(
      _db.preferencias,
    )..where((p) => p.clave.equals(clave))).go();
  }
}

final preferenciasRepositoryProvider = Provider<PreferenciasRepository>(
  (ref) => PreferenciasRepository(ref.watch(appDatabaseProvider)),
);
