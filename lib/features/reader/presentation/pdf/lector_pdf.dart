import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/preferencias_repository.dart';
import '../../../library/data/biblioteca_repository.dart';
import '../../data/engines/pdf/disposicion_pdf.dart';
import '../../data/engines/pdf/pdf_reader_engine.dart';
import '../../domain/reader_engine.dart';
import '../widgets/marco_lector.dart';

enum _AccionPdf { ajustarAncho, ajustarPagina, recortar }

/// Lector de PDF: une el motor ([PdfReaderEngine]), el visor de pdfrx y el
/// marco común, y guarda la posición de lectura.
class LectorPdf extends ConsumerStatefulWidget {
  const LectorPdf({
    super.key,
    required this.libro,
    required this.modoInicial,
    required this.recortarInicial,
  });

  final Libro libro;
  final ModoPdf modoInicial;
  final bool recortarInicial;

  @override
  ConsumerState<LectorPdf> createState() => _LectorPdfState();
}

class _LectorPdfState extends ConsumerState<LectorPdf> {
  late final PdfReaderEngine _motor;
  late final BibliotecaRepository _repositorio;
  late final PreferenciasRepository _preferencias;
  late final Widget _vista;
  final _barrasVisibles = ValueNotifier<bool>(true);

  Timer? _temporizadorGuardado;
  PosicionLectura? _posicionSinGuardar;

  @override
  void initState() {
    super.initState();
    // Se guardan aquí porque `ref` no se puede usar dentro de dispose().
    _repositorio = ref.read(bibliotecaRepositoryProvider);
    _preferencias = ref.read(preferenciasRepositoryProvider);

    _motor =
        PdfReaderEngine(
            modo: widget.modoInicial,
            recortarMargenes: widget.recortarInicial,
          )
          ..alTocarCentro = (() =>
              _barrasVisibles.value = !_barrasVisibles.value)
          ..open(widget.libro.ruta, posicionInicial: widget.libro.posicion);
    _motor.currentPosition.addListener(_alCambiarPosicion);
    _vista = _VistaPdf(motor: _motor);
  }

  @override
  void dispose() {
    _temporizadorGuardado?.cancel();
    _guardarPosicion();
    _motor.currentPosition.removeListener(_alCambiarPosicion);
    _motor.dispose();
    _barrasVisibles.dispose();
    super.dispose();
  }

  /// Guarda la posición poco después de dejar de pasar páginas, para no
  /// escribir en la base de datos en cada página de un desplazamiento rápido.
  void _alCambiarPosicion() {
    final posicion = _motor.currentPosition.value;
    if (posicion == null) return;
    _posicionSinGuardar = posicion;
    _temporizadorGuardado?.cancel();
    _temporizadorGuardado = Timer(
      const Duration(milliseconds: 700),
      _guardarPosicion,
    );
  }

  void _guardarPosicion() {
    final posicion = _posicionSinGuardar;
    if (posicion == null) return;
    _posicionSinGuardar = null;
    _repositorio.guardarProgreso(
      widget.libro.id,
      posicion: posicion.localizador,
      progreso: posicion.progreso,
      terminado: posicion.esFinal,
    );
  }

  void _alternarModo() {
    final nuevo = _motor.modo.value == ModoPdf.pagina
        ? ModoPdf.continuo
        : ModoPdf.pagina;
    _motor.cambiarModo(nuevo);
    _preferencias.guardar(ClavesPreferencias.lectorPdfModo, nuevo.name);
  }

  void _alElegir(_AccionPdf accion) {
    switch (accion) {
      case _AccionPdf.ajustarAncho:
        _motor.ajustarAncho();
      case _AccionPdf.ajustarPagina:
        _motor.ajustarPagina();
      case _AccionPdf.recortar:
        final activo = !_motor.recortar.value;
        _motor.cambiarRecorte(activo);
        _preferencias.guardarBool(ClavesPreferencias.lectorPdfRecortar, activo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MarcoLector(
      engine: _motor,
      titulo: widget.libro.titulo,
      vista: _vista,
      barrasVisibles: _barrasVisibles,
      acciones: [
        ValueListenableBuilder<ModoPdf>(
          valueListenable: _motor.modo,
          builder: (context, modo, _) => IconButton(
            icon: Icon(
              modo == ModoPdf.pagina
                  ? Icons.swap_vert
                  : Icons.auto_stories_outlined,
            ),
            tooltip: modo == ModoPdf.pagina
                ? 'Cambiar a desplazamiento continuo'
                : 'Cambiar a página a página',
            onPressed: _alternarModo,
          ),
        ),
        PopupMenuButton<_AccionPdf>(
          tooltip: 'Ajuste de página',
          onSelected: _alElegir,
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: _AccionPdf.ajustarAncho,
              child: Text('Ajustar al ancho'),
            ),
            const PopupMenuItem(
              value: _AccionPdf.ajustarPagina,
              child: Text('Ajustar a la página'),
            ),
            CheckedPopupMenuItem(
              value: _AccionPdf.recortar,
              checked: _motor.recortar.value,
              child: const Text('Recortar márgenes'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Visor de pdfrx configurado por el motor. Se crea una sola vez; solo se
/// reconstruye al cambiar de modo o de tamaño.
class _VistaPdf extends StatelessWidget {
  const _VistaPdf({required this.motor});

  final PdfReaderEngine motor;

  /// Zoom 1 siempre equivale a "ajustado" (ver `calcularDisposicion`).
  static double? _zoomInicial(
    PdfDocument _,
    PdfViewerController _,
    double _,
    double _,
  ) => 1;

  @override
  Widget build(BuildContext context) {
    final fondo = Theme.of(context).colorScheme.surfaceContainerHighest;
    final resaltados = <PdfViewerPagePaintCallback>[motor.pintarCoincidencias];

    return LayoutBuilder(
      builder: (context, limites) {
        motor.alCambiarVista(limites.biggest);
        return ValueListenableBuilder<ModoPdf>(
          valueListenable: motor.modo,
          builder: (context, _, _) => PdfViewer.file(
            motor.ruta,
            controller: motor.controlador,
            initialPageNumber: motor.paginaInicial,
            params: PdfViewerParams(
              layoutPages: motor.disponerPaginas,
              sizeDelegateProvider: PdfViewerSizeDelegateProviderLegacy(
                minScale: motor.escalaMinima,
                maxScale: PdfReaderEngine.escalaMaxima,
                useAlternativeFitScaleAsMinScale: false,
                calculateInitialZoom: _zoomInicial,
              ),
              backgroundColor: fondo,
              // Memoria: solo se mantienen renderizadas las páginas visibles
              // y una pantalla de margen en cada sentido (las vecinas); el
              // resto se libera al superar el límite.
              horizontalCacheExtent: 1,
              verticalCacheExtent: 1,
              maxImageBytesCachedOnMemory: 64 * 1024 * 1024,
              limitRenderingCache: true,
              textSelectionParams: const PdfTextSelectionParams(enabled: false),
              matchTextColor: Colors.yellow.withValues(alpha: 0.45),
              activeMatchTextColor: Colors.orange.withValues(alpha: 0.6),
              pagePaintCallbacks: resaltados,
              onViewerReady: motor.alEstarListo,
              onPageChanged: motor.alCambiarPagina,
              onInteractionStart: motor.alEmpezarGesto,
              onInteractionEnd: motor.alTerminarGesto,
              onGeneralTap: motor.alTocar,
              // Sin teclado físico no hace falta, y así el visor no le quita
              // el foco al campo de búsqueda.
              keyHandlerParams: const PdfViewerKeyHandlerParams(
                autofocus: false,
              ),
            ),
          ),
        );
      },
    );
  }
}
