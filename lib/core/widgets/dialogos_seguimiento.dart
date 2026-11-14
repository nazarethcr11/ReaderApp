// Diálogos del seguimiento de lectura que comparten la biblioteca y el
// lector. Solo preguntan: quien los llama aplica la respuesta.
import 'package:material_ui/material_ui.dart';

/// "¿Terminaste el libro?" al llegar a la última página. Devuelve true si
/// el usuario lo marca como terminado.
Future<bool> preguntarSiTermino(BuildContext context, String titulo) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('¿Terminaste el libro?'),
      content: Text('Has llegado al final de «$titulo».'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(false),
          child: const Text('Todavía no'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogo).pop(true),
          child: const Text('Marcar como terminado'),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Al dejar un libro que se estaba leyendo: qué hacer con la lectura en
/// curso. true = cerrarla con fecha de hoy, false = descartarla, null =
/// cancelar el cambio.
Future<bool?> preguntarCerrarPeriodo(BuildContext context, String estado) {
  return showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Lectura en curso'),
      content: Text(
        'Este libro tiene una lectura en curso. Antes de marcarlo como '
        '«$estado», ¿qué quieres hacer con ella?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(false),
          child: const Text('Descartarla'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogo).pop(true),
          child: const Text('Cerrarla hoy'),
        ),
      ],
    ),
  );
}

/// Puntaje de 1 a 5 en pasos de 0,25. Devuelve null si se omite.
Future<double?> pedirPuntaje(
  BuildContext context, {
  required String titulo,
  double? inicial,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _DialogoPuntaje(titulo: titulo, inicial: inicial ?? 3),
  );
}

class _DialogoPuntaje extends StatefulWidget {
  const _DialogoPuntaje({required this.titulo, required this.inicial});

  final String titulo;
  final double inicial;

  @override
  State<_DialogoPuntaje> createState() => _DialogoPuntajeState();
}

class _DialogoPuntajeState extends State<_DialogoPuntaje> {
  late double _valor = widget.inicial;

  String get _texto {
    var texto = _valor.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    texto = texto.replaceAll('.', ',');
    return texto;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return AlertDialog(
      title: const Text('¿Qué puntaje le das?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  _valor >= i
                      ? Icons.star
                      : _valor > i - 1
                      ? Icons.star_half
                      : Icons.star_border,
                  color: tema.colorScheme.primary,
                ),
              const SizedBox(width: 12),
              Text(_texto, style: tema.textTheme.titleLarge),
            ],
          ),
          Slider(
            value: _valor,
            min: 1,
            max: 5,
            divisions: 16,
            label: _texto,
            onChanged: (v) => setState(() => _valor = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Omitir'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_valor),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
