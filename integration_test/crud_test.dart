import 'package:app_de_notas/data/database/database_helper.dart';
import 'package:app_de_notas/data/repositories/nota_repository.dart';
import 'package:app_de_notas/models/nota.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';

/// Prueba el CRUD y la búsqueda con SQLite real (se ejecuta en el teléfono).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late DatabaseHelper helper;
  late NotaRepository repo;

  setUp(() async {
    helper = DatabaseHelper.paraPruebas(inMemoryDatabasePath);
    repo = NotaRepository(helper);
  });
  tearDown(() => helper.cerrar());

  Nota nueva(String t, String c, {bool fav = false}) => Nota(
    titulo: t,
    contenido: c,
    fechaCreacion: DateTime.now(),
    fechaModificacion: DateTime.now(),
    favorita: fav,
  );

  testWidgets('insertar y listar con id generado', (_) async {
    final id = await repo.insertar(nueva('A', 'uno'));
    expect(id, greaterThan(0));
    expect((await repo.obtenerTodas()).single.id, id);
  });

  testWidgets('actualizar solo cambia la nota indicada', (_) async {
    final a = await repo.insertar(nueva('A', 'uno'));
    final b = await repo.insertar(nueva('B', 'dos'));
    final nota = (await repo.obtenerPorId(a))!;
    await repo.actualizar(nota.copyWith(titulo: 'A editada'));
    expect((await repo.obtenerPorId(a))!.titulo, 'A editada');
    expect((await repo.obtenerPorId(b))!.titulo, 'B');
    expect((await repo.obtenerTodas()).length, 2);
  });

  testWidgets('eliminar quita solo la nota indicada', (_) async {
    final a = await repo.insertar(nueva('A', 'uno'));
    final b = await repo.insertar(nueva('B', 'dos'));
    expect(await repo.eliminar(a), 1);
    expect(await repo.obtenerPorId(a), isNull);
    expect(await repo.obtenerPorId(b), isNotNull);
  });

  testWidgets('apóstrofe en el título no rompe SQLite', (_) async {
    await repo.insertar(nueva("Reunión con D'Angelo", 'Pendientes'));
    final r = await repo.buscar("D'Angelo");
    expect(r.single.titulo, "Reunión con D'Angelo");
  });

  testWidgets('búsqueda por título, contenido y sin resultados', (_) async {
    await repo.insertar(nueva('Repasar SQLite', 'whereArgs'));
    await repo.insertar(nueva('Compras', 'leche y pan'));
    expect((await repo.buscar('sqlite')).length, 1);
    expect((await repo.buscar('pan')).single.titulo, 'Compras');
    expect(await repo.buscar('zzz'), isEmpty);
  });

  testWidgets('% y _ se buscan como texto literal', (_) async {
    await repo.insertar(nueva('Descuento 100%', 'oferta'));
    await repo.insertar(nueva('Otra nota', 'sin símbolo'));
    expect((await repo.buscar('%')).single.titulo, 'Descuento 100%');
  });

  testWidgets('orden: favoritas primero, luego más reciente', (_) async {
    await repo.insertar(nueva('Normal', 'x'));
    await repo.insertar(nueva('Favorita', 'y', fav: true));
    expect((await repo.obtenerTodas()).first.titulo, 'Favorita');
  });
}
