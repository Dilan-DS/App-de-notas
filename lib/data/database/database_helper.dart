import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Centraliza la conexión a SQLite. Solo existe una conexión reutilizable.
class DatabaseHelper {
  DatabaseHelper._(this._rutaPersonalizada);

  /// Instancia única usada por la aplicación.
  static final DatabaseHelper instancia = DatabaseHelper._(null);

  /// Instancia con otra ruta (por ejemplo, base en memoria para pruebas).
  factory DatabaseHelper.paraPruebas(String ruta) => DatabaseHelper._(ruta);

  static const nombreBase = 'notas.db';
  static const tablaNotas = 'notas';

  final String? _rutaPersonalizada;
  Database? _db;

  Future<Database> get database async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    // getDatabasesPath() devuelve la carpeta privada de bases de datos de la app.
    final ruta =
        _rutaPersonalizada ?? join(await getDatabasesPath(), nombreBase);
    return openDatabase(
      ruta,
      version: 1,
      // onCreate solo se ejecuta la primera vez, cuando el archivo no existe.
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tablaNotas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            contenido TEXT NOT NULL,
            fechaCreacion INTEGER NOT NULL,
            fechaModificacion INTEGER NOT NULL,
            favorita INTEGER NOT NULL DEFAULT 0
              CHECK (favorita IN (0, 1))
          )
        ''');
      },
    );
  }

  Future<void> cerrar() async {
    await _db?.close();
    _db = null;
  }
}
