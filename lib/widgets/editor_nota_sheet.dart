import 'package:flutter/material.dart';

import '../models/nota.dart';

/// Un título vacío o solo con espacios no es válido.
String? validarTitulo(String? valor) => (valor == null || valor.trim().isEmpty)
    ? 'Escribe un título para la nota'
    : null;

/// Hoja inferior (modal sheet) única para crear (nota == null) y editar.
/// Devuelve la [Nota] lista para guardar, o null si se cancela.
class EditorNotaSheet extends StatefulWidget {
  const EditorNotaSheet({super.key, this.nota});

  final Nota? nota;

  /// Abre la hoja y devuelve la nota a guardar (o null si se cancela).
  static Future<Nota?> mostrar(BuildContext context, {Nota? nota}) {
    return showModalBottomSheet<Nota>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => EditorNotaSheet(nota: nota),
    );
  }

  @override
  State<EditorNotaSheet> createState() => _EditorNotaSheetState();
}

class _EditorNotaSheetState extends State<EditorNotaSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _contenido;
  late bool _favorita;
  bool _guardando = false;

  bool get _esEdicion => widget.nota != null;

  /// Hay cambios sin guardar respecto a lo que se cargó.
  bool get _hayCambios {
    final n = widget.nota;
    return _titulo.text != (n?.titulo ?? '') ||
        _contenido.text != (n?.contenido ?? '') ||
        _favorita != (n?.favorita ?? false);
  }

  @override
  void initState() {
    super.initState();
    _titulo = TextEditingController(text: widget.nota?.titulo ?? '');
    _contenido = TextEditingController(text: widget.nota?.contenido ?? '');
    _favorita = widget.nota?.favorita ?? false;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _contenido.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_guardando) return; // evita guardar dos veces por pulsaciones repetidas
    if (!_formKey.currentState!.validate()) return;
    _guardando = true;
    FocusScope.of(context).unfocus();
    final ahora = DateTime.now();
    final original = widget.nota;
    final nota = Nota(
      id: original?.id, // se conserva el id al editar
      titulo: _titulo.text.trim(),
      contenido: _contenido.text.trim(),
      fechaCreacion: original?.fechaCreacion ?? ahora,
      fechaModificacion: ahora,
      favorita: _favorita,
    );
    Navigator.of(context).pop(nota);
  }

  Future<void> _confirmarSalida() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Descartar los cambios?'),
        content: const Text('Tienes cambios sin guardar en esta nota.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir editando'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (salir == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    const estrella = Color(0xFFF2A900);
    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (seSalio, _) {
        if (!seSalio) _confirmarSalida();
      },
      child: Padding(
        // Sube la hoja por encima del teclado.
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        // Campos con relleno distinto al de la hoja para que se distingan.
        child: Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: Theme.of(context).inputDecorationTheme
                .copyWith(fillColor: cs.surfaceContainerHighest),
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _esEdicion ? 'Editar nota' : 'Nueva nota',
                          style: texto.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cerrar',
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titulo,
                    validator: validarTitulo,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Título',
                      hintText: 'Título de la nota',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _contenido,
                    minLines: 5,
                    maxLines: 10,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Contenido',
                      hintText: 'Escribe aquí tu nota',
                      alignLabelWithHint: true,
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: const Text('Nota favorita'),
                    secondary: Icon(
                      _favorita
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: _favorita ? estrella : cs.onSurfaceVariant,
                    ),
                    value: _favorita,
                    onChanged: (v) => setState(() => _favorita = v),
                  ),
                  const SizedBox(height: 4),
                  FilledButton.icon(
                    onPressed: _guardar,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Guardar nota'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
