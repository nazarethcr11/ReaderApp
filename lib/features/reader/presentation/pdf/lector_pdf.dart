import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/preferencias_repository.dart';
import '../../../library/data/biblioteca_repository.dart';
import '../../data/engines/pdf/disposicion_pdf.dart';
import '../../data/engines/pdf/pdf_reader_engine.dart';
import '../../data/preferencias_lector.dart';
import '../guardado_posicion.dart';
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
    required this.ajustesIniciales,
    this.posicionInicial,
  });

  final Libro libro;

  /// Página donde se quedó la lectura; null si nunca se ha abierto.
  final String? posicionInicial;
  final ModoPdf modoInicial;
  final bool recortarInicial;
  final EstadoAjustes ajustesIniciales;

  @override
  ConsumerState<LectorPdf> createState() => _LectorPdfState();
}

class _LectorPdfState extends ConsumerState<LectorPdf> {
  late final PdfReaderEngine _motor;
  late final ControlAjustes _control;
  late final GuardadoPosicion _guardado;
  late final PreferenciasRepository _preferencias;
  late final Widget _vista;

  // El libro se abre a pantalla completa; tocar el centro muestra las barras.
  final _barrasVisibles = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Se guarda aquí porque `ref` no se puede usar más tarde, al cerrar.
    _preferencias = ref.read(preferenciasRepositoryProvider);
    final biblioteca = ref.read(bibliotecaRepositoryProvider);

    _control = ControlAjustes(
      preferencias: _preferencias,
      biblioteca: biblioteca,
      libroId: widget.libro.id,
      inicial: widget.ajustesIniciales,
    );
    _motor =
        PdfReaderEngine(
            modo: widget.modoInicial,
            recortarMargenes: widget.recortarInicial,
          )
          ..alTocarCentro = (() =>
              _barrasVisibles.value = !_barrasVisibles.value)
          ..open(widget.libro.ruta, posicionInicial: widget.posicionInicial);
    _guardado = GuardadoPosicion(
      repositorio: biblioteca,
      libroId: widget.libro.id,
      engine: _motor,
    );
    _vista = _VistaPdf(
      motor: _motor,
      // Si el PDF no abre, se muestran las barras para poder volver atrás.
      alFallar: () => _barrasVisibles.value = true,
    );
  }

  @override
  void dispose() {
    _guardado.dispose();
    _motor.dispose();
    _control.dispose();
    _barrasVisibles.dispose();
    super.dispose();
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
      libro: widget.libro,
      vista: _vista,
      barrasVisibles: _barrasVisibles,
      control: _control,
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
/// reconstruye al cambiar de modo, de tamaño o de tema.
class _VistaPdf extends StatelessWidget {
  const _VistaPdf({required this.motor, required this.alFallar});

  final PdfReaderEngine motor;

  /// Se llama si el documento no se pudo cargar.
  final VoidCallback alFallar;

  /// Invierte los colores de la página: blanco pasa a negro y al revés.
  static const _invertir = ColorFilter.matrix(<double>[
    -1, 0, 0, 0, 255, //
    0, -1, 0, 0, 255, //
    0, 0, -1, 0, 255, //
    0, 0, 0, 1, 0, //
  ]);

  /// Zoom 1 siempre equivale a "ajustado" (ver `calcularDisposicion`).
  static double? _zoomInicial(
    PdfDocument _,
    PdfViewerController _,
    double _,
    double _,
  ) => 1;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final resaltados = <PdfViewerPagePaintCallback>[motor.pintarCoincidencias];

    return LayoutBuilder(
      builder: (context, limites) {
        motor.alCambiarVista(limites.biggest);
        return ListenableBuilder(
          listenable: Listenable.merge([motor.modo, motor.invertirColores]),
          builder: (context, _) {
            final invertir = motor.invertirColores.value;
            return PdfViewer.file(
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
                backgroundColor: invertir
                    ? Colors.black
                    : colores.surfaceContainerHighest,
                // Temas oscuros: se invierten los colores de las páginas.
                pageImageColorFilter: invertir ? _invertir : null,
                // Memoria: solo se mantienen renderizadas las páginas
                // visibles y una pantalla de margen en cada sentido (las
                // vecinas); el resto se libera al superar el límite.
                horizontalCacheExtent: 1,
                verticalCacheExtent: 1,
                maxImageBytesCachedOnMemory: 64 * 1024 * 1024,
                limitRenderingCache: true,
                textSelectionParams: const PdfTextSelectionParams(
                  enabled: false,
                ),
                matchTextColor: Colors.yellow.withValues(alpha: 0.45),
                activeMatchTextColor: Colors.orange.withValues(alpha: 0.6),
                pagePaintCallbacks: resaltados,
                onViewerReady: motor.alEstarListo,
                onDocumentLoadFinished: (_, cargado) {
                  if (!cargado) alFallar();
                },
                onPageChanged: motor.alCambiarPagina,
                onInteractionStart: motor.alEmpezarGesto,
                onInteractionEnd: motor.alTerminarGesto,
                onGeneralTap: motor.alTocar,
                // PDF dañado o con contraseña: aviso en vez del error técnico.
                errorBannerBuilder: (context, error, _, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      '$error'.toLowerCase().contains('password')
                          ? 'Este PDF está protegido con contraseña.\n\n'
                                'MiLector todavía no puede abrir PDF protegidos.'
                          : 'No se pudo abrir el PDF.\n\n'
                                'El archivo puede estar dañado o incompleto.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                // Sin teclado físico no hace falta, y así el visor no le
                // quita el foco al campo de búsqueda.
                keyHandlerParams: const PdfViewerKeyHandlerParams(
                  autofocus: false,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
