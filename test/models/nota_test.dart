import 'package:app_de_notas/data/repositories/nota_repository.dart';
import 'package:app_de_notas/models/nota.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final creacion = DateTime(2026, 12, 20, 10, 30);
  final modificacion = DateTime(2026, 12, 21, 8, 15);

  Nota crear({
    int? id,
    bool favorita = true,
    String titulo = 'Repasar SQLite',
  }) => Nota(
    id: id,
    titulo: titulo,
    contenido: 'Contenido de prueba',
    fechaCreacion: creacion,
    fechaModificacion: modificacion,
    favorita: favorita,
  );

  group('toMap', () {
    test('convierte las fechas a milisegundos enteros', () {
      final map = crear().toMap();
      expect(map['fechaCreacion'], creacion.millisecondsSinceEpoch);
      expect(map['fechaModificacion'], modificacion.millisecondsSinceEpoch);
      expect(map['fechaCreacion'], isA<int>());
    });

    test('verdadero se guarda como 1', () {
      expect(crear(favorita: true).toMap()['favorita'], 1);
    });

    test('falso se guarda como 0', () {
      expect(crear(favorita: false).toMap()['favorita'], 0);
    });
  });

  group('fromMap', () {
    test('reconstruye la nota original', () {
      final nota = Nota.fromMap(crear(id: 7).toMap());
      expect(nota.id, 7);
      expect(nota.titulo, 'Repasar SQLite');
      expect(nota.fechaCreacion, creacion);
      expect(nota.fechaModificacion, modificacion);
      expect(nota.favorita, isTrue);
    });

    test('recupera el booleano 0 como falso', () {
      expect(Nota.fromMap(crear(favorita: false).toMap()).favorita, isFalse);
    });

    test('conserva apóstrofes y tildes', () {
      final nota = Nota.fromMap(crear(titulo: "Reunión con D'Angelo").toMap());
      expect(nota.titulo, "Reunión con D'Angelo");
    });
  });

  test('copyWith conserva id y fecha de creación', () {
    final editada = crear(id: 3).copyWith(titulo: 'Nuevo', favorita: false);
    expect(editada.id, 3);
    expect(editada.fechaCreacion, creacion);
    expect(editada.titulo, 'Nuevo');
    expect(editada.favorita, isFalse);
  });

  test('escaparLike trata % y _ como texto normal', () {
    expect(NotaRepository.escaparLike('100%_ok'), r'100\%\_ok');
    expect(NotaRepository.escaparLike("D'Angelo"), "D'Angelo");
  });
}
