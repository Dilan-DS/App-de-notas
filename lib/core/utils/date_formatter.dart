/// Formatea fechas en español sin depender de paquetes externos.
class DateFormatter {
  static const _meses = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String _dos(int n) => n.toString().padLeft(2, '0');

  /// Ejemplo: "21 dic 2026, 14:05".
  static String fechaHora(DateTime f) =>
      '${f.day} ${_meses[f.month - 1]} ${f.year}, ${_dos(f.hour)}:${_dos(f.minute)}';
}
