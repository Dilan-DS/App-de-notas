import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/notas_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/nota.dart';
import '../widgets/delete_confirmation_dialog.dart';
import '../widgets/editor_nota_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/nota_card.dart';
import '../widgets/search_bar_widget.dart';

/// Pantalla principal: encabezado, interruptor de tema, buscador y lista.
class NotasScreen extends StatefulWidget {
  const NotasScreen({
    super.key,
    required this.themeController,
    this.controller,
  });

  final ThemeController themeController;
  final NotasController? controller;

  @override
  State<NotasScreen> createState() => _NotasScreenState();
}

class _NotasScreenState extends State<NotasScreen> {
  late final NotasController _notas;
  final _busqueda = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notas = widget.controller ?? NotasController();
    _notas.cargar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    _notas.dispose();
    super.dispose();
  }

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirEditor([Nota? nota]) async {
    final resultado = await EditorNotaSheet.mostrar(context, nota: nota);
    if (resultado == null || !mounted) return;
    final ok = await _notas.guardar(resultado);
    if (!mounted) return;
    _mensaje(
      ok
          ? (nota == null ? 'Nota guardada' : 'Cambios guardados')
          : 'No se pudo guardar la nota',
    );
  }

  Future<void> _eliminar(Nota nota) async {
    if (nota.id == null) return;
    final confirmado = await confirmarEliminacion(context);
    if (!confirmado || !mounted) return; // Cancelar: no se toca la base
    final ok = await _notas.eliminar(nota.id!);
    if (!mounted) return;
    _mensaje(ok ? 'Nota eliminada' : 'No se pudo eliminar la nota');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Barra de estado transparente con iconos según el tema.
      value: (oscuro ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Theme.of(context).scaffoldBackgroundColor,
          ),
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _abrirEditor(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva nota'),
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _notas,
            builder: (context, _) {
              final lista = _notas.notas;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mis Notas',
                                style: texto.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _notas.buscando
                                    ? '${lista.length} resultado${lista.length == 1 ? '' : 's'}'
                                    : '${lista.length} nota${lista.length == 1 ? '' : 's'}',
                                style: texto.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ListenableBuilder(
                          listenable: widget.themeController,
                          builder: (_, _) => Row(
                            children: [
                              Icon(
                                widget.themeController.modoOscuro
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_rounded,
                                size: 20,
                                color: cs.onSurfaceVariant,
                              ),
                              Switch(
                                key: const Key('switch_modo_oscuro'),
                                value: widget.themeController.modoOscuro,
                                onChanged: widget.themeController.cambiar,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: SearchBarWidget(
                      controller: _busqueda,
                      onChanged: _notas.buscar,
                    ),
                  ),
                  Expanded(child: _contenido(lista)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _contenido(List<Nota> lista) {
    if (!_notas.cargado) return const SizedBox.shrink();
    if (_notas.error != null && lista.isEmpty) {
      return EmptyState(
        icono: Icons.error_outline_rounded,
        titulo: 'Algo salió mal',
        mensaje: _notas.error!,
      );
    }
    if (lista.isEmpty) {
      return _notas.buscando
          ? const EmptyState(
              icono: Icons.search_off_rounded,
              titulo: 'Sin coincidencias',
              mensaje: 'No encontramos notas con ese texto.',
            )
          : const EmptyState();
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: lista.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final nota = lista[i];
        return NotaCard(
          key: ValueKey(nota.id),
          nota: nota,
          onTap: () => _abrirEditor(nota),
          onFavorita: () => _notas.alternarFavorita(nota),
          onEliminar: () => _eliminar(nota),
        );
      },
    );
  }
}
