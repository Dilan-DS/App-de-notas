import 'package:flutter/material.dart';

/// Mensaje que se muestra cuando no hay notas o la búsqueda no encuentra nada.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icono = Icons.sticky_note_2_outlined,
    this.titulo = 'Todavía no tienes notas',
    this.mensaje = 'Crea tu primera nota para comenzar.',
  });

  final IconData icono;
  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 44, color: cs.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: texto.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
