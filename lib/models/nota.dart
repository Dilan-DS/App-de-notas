/// Modelo de una nota. Se guarda en la tabla `notas` de SQLite.
///
/// SQLite solo conoce INTEGER, REAL, TEXT y BLOB, por eso las fechas y el
/// booleano se convierten en [toMap] y se reconstruyen en [Nota.fromMap].
class Nota {
  const Nota({
    this.id,
    required this.titulo,
    required this.contenido,
    required this.fechaCreacion,
    required this.fechaModificacion,
    this.favorita = false,
  });

  /// `null` hasta que SQLite lo genera con AUTOINCREMENT al insertar.
  final int? id;
  final String titulo;
  final String contenido;
  final DateTime fechaCreacion;
  final DateTime fechaModificacion;
  final bool favorita;

  /// Objeto -> Map para insertar o actualizar en SQLite.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      // Fecha como entero: milisegundos desde 1970 (no como texto).
      'fechaCreacion': fechaCreacion.millisecondsSinceEpoch,
      'fechaModificacion': fechaModificacion.millisecondsSinceEpoch,
      // Booleano como entero: 1 = verdadero, 0 = falso.
      'favorita': favorita ? 1 : 0,
    };
  }

  /// Map (fila de SQLite) -> objeto.
  factory Nota.fromMap(Map<String, Object?> map) {
    return Nota(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      contenido: map['contenido'] as String,
      fechaCreacion: DateTime.fromMillisecondsSinceEpoch(
        map['fechaCreacion'] as int,
      ),
      fechaModificacion: DateTime.fromMillisecondsSinceEpoch(
        map['fechaModificacion'] as int,
      ),
      favorita: map['favorita'] == 1,
    );
  }

  Nota copyWith({
    String? titulo,
    String? contenido,
    DateTime? fechaModificacion,
    bool? favorita,
  }) {
    return Nota(
      id: id,
      titulo: titulo ?? this.titulo,
      contenido: contenido ?? this.contenido,
      fechaCreacion: fechaCreacion,
      fechaModificacion: fechaModificacion ?? this.fechaModificacion,
      favorita: favorita ?? this.favorita,
    );
  }
}
