import '../../models/nota.dart';
import '../database/database_helper.dart';

/// Todas las consultas SQL del proyecto están aquí (nunca en los widgets).
/// Toda condición usa `where` + `whereArgs`: los datos del usuario viajan
/// como parámetros y jamás se concatenan dentro del SQL.
class NotaRepository {
  NotaRepository([DatabaseHelper? helper])
    : _helper = helper ?? DatabaseHelper.instancia;

  final DatabaseHelper _helper;

  // Favoritas primero y, dentro de cada grupo, la más reciente primero.
  static const _orden = 'favorita DESC, fechaModificacion DESC';

  /// CREATE: devuelve el id que genera SQLite.
  Future<int> insertar(Nota nota) async {
    final db = await _helper.database;
    final datos = nota.toMap()..remove('id'); // el id lo asigna SQLite
    return db.insert(DatabaseHelper.tablaNotas, datos);
  }

  /// READ: todas las notas, sin condiciones.
  Future<List<Nota>> obtenerTodas() async {
    final db = await _helper.database;
    final filas = await db.query(DatabaseHelper.tablaNotas, orderBy: _orden);
    return filas.map(Nota.fromMap).toList();
  }

  /// READ: una nota por id, con whereArgs.
  Future<Nota?> obtenerPorId(int id) async {
    final db = await _helper.database;
    final filas = await db.query(
      DatabaseHelper.tablaNotas,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return filas.isEmpty ? null : Nota.fromMap(filas.first);
  }

  /// UPDATE: modifica solo la fila con ese id.
  Future<int> actualizar(Nota nota) async {
    final db = await _helper.database;
    return db.update(
      DatabaseHelper.tablaNotas,
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  /// DELETE: elimina solo la fila con ese id.
  Future<int> eliminar(int id) async {
    final db = await _helper.database;
    return db.delete(
      DatabaseHelper.tablaNotas,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Reto: búsqueda con LIKE por título o contenido.
  Future<List<Nota>> buscar(String texto) async {
    final db = await _helper.database;
    final patron = '%${escaparLike(texto)}%';
    final filas = await db.query(
      DatabaseHelper.tablaNotas,
      // El patrón va SOLO en whereArgs; el SQL no incluye texto del usuario.
      where: r"titulo LIKE ? ESCAPE '\' OR contenido LIKE ? ESCAPE '\'",
      whereArgs: [patron, patron],
      orderBy: _orden,
    );
    return filas.map(Nota.fromMap).toList();
  }

  /// Hace que % y _ se busquen como texto normal (con \ como escape).
  static String escaparLike(String texto) => texto
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
