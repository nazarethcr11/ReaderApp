import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/ajustes_lectura.dart';
import '../../domain/reader_engine.dart';

/// Línea discreta al pie del lector con la hora, la batería y el avance.
/// Qué muestra lo decide el usuario en los ajustes de lectura.
class BarraEstadoLector extends StatefulWidget {
  const BarraEstadoLector({
    super.key,
    required this.motor,
    required this.ajustes,
    required this.leerBateria,
  });

  final ReaderEngine motor;
  final AjustesLectura ajustes;

  /// Devuelve el nivel de batería (0–100) o null si no se conoce.
  final Future<int?> Function() leerBateria;

  @override
  State<BarraEstadoLector> createState() => _BarraEstadoLectorState();
}

class _BarraEstadoLectorState extends State<BarraEstadoLector> {
  Timer? _reloj;
  DateTime _ahora = DateTime.now();
  int? _bateria;

  @override
  void initState() {
    super.initState();
    _actualizar();
    // La hora y la batería cambian despacio: basta con mirar cada medio minuto.
    _reloj = Timer.periodic(const Duration(seconds: 30), (_) => _actualizar());
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  Future<void> _actualizar() async {
    final bateria = widget.ajustes.verBateria
        ? await widget.leerBateria()
        : null;
    if (!mounted) return;
    setState(() {
      _ahora = DateTime.now();
      _bateria = bateria;
    });
  }

  static String _dos(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final a = widget.ajustes;
    final estilo = TextStyle(
      fontSize: 11,
      color: Color(a.colorTexto).withValues(alpha: 0.65),
    );

    return ValueListenableBuilder<PosicionLectura?>(
      valueListenable: widget.motor.currentPosition,
      builder: (context, posicion, _) {
        final izquierda = [
          if (a.verHora) '${_dos(_ahora.hour)}:${_dos(_ahora.minute)}',
          if (a.verBateria && _bateria != null) '$_bateria %',
        ];
        final fraccion = posicion?.fraccionCapitulo;
        final minutos = posicion?.minutosCapitulo;
        final derecha = [
          if (a.verPorcentajeCapitulo && fraccion != null)
            '${(fraccion * 100).round()} % del capítulo',
          if (a.verTiempoCapitulo && minutos != null)
            minutos < 1
                ? 'menos de 1 min'
                : '${minutos.round()} min del capítulo',
          if (a.verPagina && posicion != null)
            '${posicion.indice} de ${posicion.total}',
        ];
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              children: [
                Text(izquierda.join('  ·  '), style: estilo),
                const Spacer(),
                Flexible(
                  child: Text(
                    derecha.join('  ·  '),
                    style: estilo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
