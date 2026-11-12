import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formats/formato_libro.dart';
import '../../../core/router/rutas.dart';
import '../../../core/storage/archivo_recibido.dart';

/// Pantalla provisional para archivos abiertos con "Abrir con…".
/// Muestra sus datos hasta que exista el lector.
class ArchivoRecibidoScreen extends StatelessWidget {
  const ArchivoRecibidoScreen({super.key, required this.archivo});

  final ArchivoRecibido archivo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final formato = FormatoLibro.desdeNombre(archivo.nombre);
    final tamano = archivo.tamano;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cerrar',
          // Si la app se abrió directamente con el archivo no hay pantalla
          // anterior: se va a la biblioteca.
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Rutas.biblioteca),
        ),
        title: const Text('Archivo recibido'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 64,
            color: tema.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            archivo.nombre,
            style: tema.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'El lector todavía no está disponible. '
            'Estos son los datos del archivo recibido:',
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _Dato(etiqueta: 'Nombre', valor: archivo.nombre),
          _Dato(
            etiqueta: 'Ruta',
            valor:
                archivo.ruta ??
                'No disponible: la app de origen solo entregó una URI.',
          ),
          _Dato(etiqueta: 'URI', valor: archivo.uri),
          _Dato(
            etiqueta: 'Formato',
            valor: formato?.etiqueta ?? 'No reconocido',
          ),
          _Dato(etiqueta: 'Tipo MIME', valor: archivo.mime ?? 'Desconocido'),
          if (tamano != null)
            _Dato(etiqueta: 'Tamaño', valor: _formatearTamano(tamano)),
        ],
      ),
    );
  }

  static String _formatearTamano(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(etiqueta),
      subtitle: SelectableText(valor),
    );
  }
}
