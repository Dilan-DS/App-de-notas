import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/date_formatter.dart';
import '../models/nota.dart';

/// Tarjeta de una nota en la lista.
class NotaCard extends StatelessWidget {
  const NotaCard({
    super.key,
    required this.nota,
    required this.onTap,
    required this.onFavorita,
    required this.onEliminar,
  });

  final Nota nota;
  final VoidCallback onTap;
  final VoidCallback onFavorita;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      nota.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: texto.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: nota.favorita
                        ? 'Quitar de favoritas'
                        : 'Marcar como favorita',
                    onPressed: onFavorita,
                    icon: Icon(
                      nota.favorita
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: nota.favorita
                          ? AppColors.estrella
                          : cs.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Eliminar nota',
                    onPressed: onEliminar,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nota.contenido,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: texto.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 14, color: cs.primary),
                        const SizedBox(width: 4),
                        Text(
                          DateFormatter.fechaHora(nota.fechaModificacion),
                          style: texto.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
