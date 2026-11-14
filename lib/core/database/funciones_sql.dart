// Funciones de Dart que las consultas SQL pueden llamar. Se registran en
// cada conexión con el `setup` de drift: en `database_provider.dart` y en la
// base de datos de los tests (`test/helpers/base_de_prueba.dart`). Si se
// añade una, hay que registrarla en los dos sitios.
import '../utils/formato.dart';

/// Nombre en SQL de [normalizarSql]: `normalizar(texto)`.
const funcionNormalizar = 'normalizar';

/// `normalizar(texto)`: minúsculas y sin acentos, igual que
/// [normalizarBusqueda]. Así la búsqueda y el orden de la biblioteca no
/// dependen de los acentos, cosa que SQLite no sabe hacer (`NOCASE` solo
/// entiende ASCII). NULL devuelve NULL.
Object? normalizarSql(List<Object?> argumentos) {
  final texto = argumentos.first;
  return texto is String ? normalizarBusqueda(texto) : texto;
}
