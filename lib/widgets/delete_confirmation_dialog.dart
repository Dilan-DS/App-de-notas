import 'package:flutter/material.dart';

/// Pregunta antes de borrar. Devuelve true solo si el usuario pulsa Eliminar.
Future<bool> confirmarEliminacion(BuildContext context) async {
  final resultado = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('¿Eliminar esta nota?'),
      content: const Text('Esta acción eliminará la nota de forma permanente.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Eliminar'),
        ),
      ],
    ),
  );
  return resultado ?? false;
}
