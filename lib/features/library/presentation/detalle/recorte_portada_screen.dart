import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/recorte_portada.dart';

/// Recorte 2:3 de una imagen para usarla como portada: se mueve y se amplía
/// la imagen dentro de un marco fijo. Devuelve el JPEG recortado con
/// `Navigator.pop`, o null si se cancela.
class RecortePortadaScreen extends StatefulWidget {
  const RecortePortadaScreen({super.key, required this.imagen});

  /// Bytes de la imagen elegida (ya orientada por el selector).
  final Uint8List imagen;

  @override
  State<RecortePortadaScreen> createState() => _RecortePortadaScreenState();
}

class _RecortePortadaScreenState extends State<RecortePortadaScreen> {
  final _transformacion = TransformationController();

  /// Tamaño en píxeles de la imagen; null mientras se decodifica.
  Size? _tamanoImagen;
  String? _error;
  bool _recortando = false;

  /// Marco y escala con los que se colocó la imagen la última vez.
  Size? _marco;
  double _escalaBase = 1;

  @override
  void initState() {
    super.initState();
    _medir();
  }

  Future<void> _medir() async {
    try {
      final imagen = await decodeImageFromList(widget.imagen);
      if (!mounted) return;
      setState(
        () => _tamanoImagen = Size(
          imagen.width.toDouble(),
          imagen.height.toDouble(),
        ),
      );
      imagen.dispose();
    } on Exception {
      if (mounted) setState(() => _error = 'No se pudo abrir la imagen.');
    }
  }

  @override
  void dispose() {
    _transformacion.dispose();
    super.dispose();
  }

  /// Coloca la imagen para que cubra el [marco], centrada.
  void _colocar(Size marco, Size imagen) {
    if (_marco == marco) return;
    _marco = marco;
    _escalaBase = [
      marco.width / imagen.width,
      marco.height / imagen.height,
    ].reduce((a, b) => a > b ? a : b);
    final ancho = imagen.width * _escalaBase;
    final alto = imagen.height * _escalaBase;
    _transformacion.value = Matrix4.translationValues(
      (marco.width - ancho) / 2,
      (marco.height - alto) / 2,
      0,
    );
  }

  Future<void> _aceptar() async {
    final marco = _marco, imagen = _tamanoImagen;
    if (marco == null || imagen == null) return;
    // Lo que se ve en el marco, en coordenadas de la imagen colocada.
    final inversa = Matrix4.inverted(_transformacion.value);
    final arribaIzquierda = MatrixUtils.transformPoint(inversa, Offset.zero);
    final abajoDerecha = MatrixUtils.transformPoint(
      inversa,
      Offset(marco.width, marco.height),
    );
    final area = ajustarRecorte(
      x: arribaIzquierda.dx / _escalaBase,
      y: arribaIzquierda.dy / _escalaBase,
      ancho: (abajoDerecha.dx - arribaIzquierda.dx) / _escalaBase,
      alto: (abajoDerecha.dy - arribaIzquierda.dy) / _escalaBase,
      anchoImagen: imagen.width.round(),
      altoImagen: imagen.height.round(),
    );

    setState(() => _recortando = true);
    try {
      final recorte = await recortarPortadaEnSegundoPlano(widget.imagen, area);
      if (mounted) Navigator.of(context).pop(recorte);
    } catch (_) {
      // Cualquier fallo (imagen ilegible, isolate…) deja volver a intentarlo.
      if (!mounted) return;
      setState(() {
        _recortando = false;
        _error = 'No se pudo recortar la imagen.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final imagen = _tamanoImagen;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Recortar portada'),
        actions: [
          TextButton(
            onPressed: imagen == null || _recortando ? null : _aceptar,
            child: const Text('Usar'),
          ),
        ],
      ),
      body: switch ((imagen, _error)) {
        (_, final String error) => Center(
          child: Text(error, style: const TextStyle(color: Colors.white)),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final Size imagen, _) => Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, limites) {
                  // El marco 2:3 más grande que cabe con un margen.
                  final disponible = Size(
                    limites.maxWidth - 48,
                    limites.maxHeight - 48,
                  );
                  final alto =
                      disponible.height < disponible.width / proporcionPortada
                      ? disponible.height
                      : disponible.width / proporcionPortada;
                  final marco = Size(alto * proporcionPortada, alto);
                  _colocar(marco, imagen);
                  return Center(
                    child: Container(
                      width: marco.width,
                      height: marco.height,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: ClipRect(
                        child: InteractiveViewer(
                          transformationController: _transformacion,
                          constrained: false,
                          minScale: 1,
                          maxScale: 6,
                          child: SizedBox(
                            width: imagen.width * _escalaBase,
                            height: imagen.height * _escalaBase,
                            child: Image.memory(
                              widget.imagen,
                              fit: BoxFit.fill,
                              filterQuality: ui.FilterQuality.medium,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: _recortando
                  ? const LinearProgressIndicator()
                  : const Text(
                      'Mueve y amplía la imagen para encuadrar la portada.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
            ),
          ],
        ),
      },
    );
  }
}
