import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/preferencias_repository.dart';
import '../../../core/formats/formato_libro.dart';
import '../../library/data/biblioteca_repository.dart';
import '../data/engines/pdf/disposicion_pdf.dart';
import 'lector_pendiente_screen.dart';
import 'pdf/lector_pdf.dart';

/// Lo que hace falta saber antes de abrir un libro.
typedef _DatosLector = ({
  Libro libro,
  bool archivoExiste,
  ModoPdf modoPdf,
  bool recortarPdf,
});

/// Pantalla de `/reader/:id`. Carga el libro y abre el lector de su formato;
/// los formatos sin lector muestran un aviso.
class LectorScreen extends ConsumerStatefulWidget {
  const LectorScreen({super.key, required this.libroId});

  final int libroId;

  @override
  ConsumerState<LectorScreen> createState() => _LectorScreenState();
}

class _LectorScreenState extends ConsumerState<LectorScreen> {
  late final Future<_DatosLector?> _carga = _cargar();

  Future<_DatosLector?> _cargar() async {
    final repositorio = ref.read(bibliotecaRepositoryProvider);
    final preferencias = ref.read(preferenciasRepositoryProvider);

    final libro = await repositorio.obtenerLibro(widget.libroId);
    if (libro == null) return null;
    // Abrir un libro anota la fecha y lo pasa de "Por leer" a "Leyendo".
    await repositorio.registrarApertura(libro.id);

    final modo = await preferencias.leer(ClavesPreferencias.lectorPdfModo);
    return (
      libro: libro,
      archivoExiste: await File(libro.ruta).exists(),
      modoPdf: ModoPdf.values.asNameMap()[modo] ?? ModoPdf.pagina,
      recortarPdf: await preferencias.leerBool(
        ClavesPreferencias.lectorPdfRecortar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DatosLector?>(
      future: _carga,
      builder: (context, estado) {
        if (estado.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final datos = estado.data;
        if (estado.hasError || datos == null) {
          return const _Aviso(
            titulo: 'Lector',
            mensaje: 'Este libro ya no está en la biblioteca.',
          );
        }
        if (!datos.archivoExiste) {
          return _Aviso(
            titulo: datos.libro.titulo,
            mensaje:
                'No se encuentra el archivo:\n${datos.libro.ruta}\n\n'
                'Vuelve a escanear la biblioteca para actualizarla.',
          );
        }
        return switch (datos.libro.formato) {
          FormatoLibro.pdf => LectorPdf(
            libro: datos.libro,
            modoInicial: datos.modoPdf,
            recortarInicial: datos.recortarPdf,
          ),
          _ => LectorPendiente(libro: datos.libro),
        };
      },
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.titulo, required this.mensaje});

  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(mensaje, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
