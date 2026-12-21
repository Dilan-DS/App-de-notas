import 'package:flutter/foundation.dart';

import '../data/repositories/nota_repository.dart';
import '../models/nota.dart';

/// Estado de la lista de notas. La interfaz solo llama a estos métodos.
class NotasController extends ChangeNotifier {
  NotasController([NotaRepository? repositorio])
    : _repo = repositorio ?? NotaRepository();

  final NotaRepository _repo;

  List<Nota> _notas = [];
  String _busqueda = '';
  String? _error;
  bool _cargado = false;
  int _consulta = 0; // evita que una respuesta lenta pise a una más reciente
  bool _disposed = false;

  List<Nota> get notas => _notas;
  String get busqueda => _busqueda;
  String? get error => _error;
  bool get cargado => _cargado;
  bool get buscando => _busqueda.trim().isNotEmpty;

  /// Recarga desde SQLite respetando la búsqueda actual.
  Future<void> cargar() async {
    final numero = ++_consulta;
    try {
      final texto = _busqueda.trim();
      final resultado = texto.isEmpty
          ? await _repo.obtenerTodas()
          : await _repo.buscar(texto);
      if (numero != _consulta || _disposed) return;
      _notas = resultado;
      _error = null;
    } catch (_) {
      if (numero != _consulta || _disposed) return;
      _error = 'No se pudieron leer las notas.';
    }
    _cargado = true;
    notifyListeners();
  }

  Future<void> buscar(String texto) {
    _busqueda = texto;
    return cargar();
  }

  /// Inserta si la nota no tiene id; actualiza si ya existe.
  Future<bool> guardar(Nota nota) async {
    try {
      if (nota.id == null) {
        await _repo.insertar(nota);
      } else {
        await _repo.actualizar(nota);
      }
      await cargar();
      return true;
    } catch (_) {
      _error = 'No se pudo guardar la nota.';
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await _repo.eliminar(id);
      await cargar();
      return true;
    } catch (_) {
      _error = 'No se pudo eliminar la nota.';
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  Future<bool> alternarFavorita(Nota nota) => guardar(
    nota.copyWith(favorita: !nota.favorita, fechaModificacion: DateTime.now()),
  );

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
