# Mis Notas

Aplicación móvil de notas hecha con **Flutter** que guarda la información en el teléfono con **SQLite** y recuerda el modo claro/oscuro con **SharedPreferences**. Funciona sin Internet.

Actividad GPE S8 – Programación Móvil (UIDE, Sede Loja).

## Funcionalidades

- Crear, listar, editar y eliminar notas (CRUD) guardadas en SQLite.
- Editor en una hoja inferior (modal sheet) reutilizada para crear y editar.
- Notas favoritas con estrella; las favoritas aparecen primero y luego las más recientes.
- Búsqueda en tiempo real por título o contenido con `LIKE` y `whereArgs`.
- Confirmación antes de eliminar y aviso si se intenta salir del editor con cambios sin guardar.
- Modo oscuro con interruptor; la preferencia se guarda y se recupera al abrir la app.
- Diseño Material 3, adaptable a distintos tamaños de pantalla.

## Tecnologías

| Tecnología | Uso |
|---|---|
| Flutter / Dart | Interfaz y lógica |
| `sqflite` | Base de datos SQLite |
| `path` | Ruta del archivo de la base de datos (`join`) |
| `shared_preferences` | Preferencia `modo_oscuro` |

## Requisitos

- Flutter 3.47 o superior (Dart 3.13).
- Android SDK y un teléfono Android con depuración USB o un emulador.

## Instalación y ejecución

```bash
git clone https://github.com/Dilan-DS/App-de-notas.git
cd App-de-notas
flutter pub get
flutter run
```

Para instalar una versión estable en el teléfono:

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Pruebas

```bash
flutter analyze
flutter test                                   # modelo y widgets
flutter test integration_test -d <id_del_telefono>   # CRUD con SQLite real
```

## Estructura del proyecto

```
lib/
  main.dart                  Lee el tema guardado y arranca la app
  app.dart                   MaterialApp, temas claro y oscuro
  core/theme/                Colores y ThemeData
  core/utils/                Formato de fechas
  models/nota.dart           Modelo Nota (toMap / fromMap)
  data/database/             Conexión única a SQLite (onCreate)
  data/repositories/         Consultas SQL (insert, query, update, delete, LIKE)
  data/preferences/          SharedPreferences del modo oscuro
  controllers/               Estado de notas y de tema (ChangeNotifier)
  screens/notas_screen.dart  Pantalla principal
  widgets/                   Tarjeta, editor, buscador, estado vacío, diálogo
test/                        Pruebas unitarias y de widgets
integration_test/            Pruebas de CRUD con SQLite en el dispositivo
```

## SQLite

La base `notas.db` se crea una sola vez en `onCreate` con la tabla `notas`:

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | INTEGER PRIMARY KEY AUTOINCREMENT | Identificador generado por SQLite |
| `titulo` | TEXT NOT NULL | Título de la nota |
| `contenido` | TEXT NOT NULL | Texto de la nota |
| `fechaCreacion` | INTEGER NOT NULL | `millisecondsSinceEpoch` |
| `fechaModificacion` | INTEGER NOT NULL | `millisecondsSinceEpoch` |
| `favorita` | INTEGER NOT NULL (0 o 1) | 1 = favorita, 0 = normal |

Todas las condiciones usan `where` con `whereArgs`; los datos del usuario nunca se concatenan dentro del SQL.

## SharedPreferences

Guarda un solo valor, la clave `modo_oscuro` (booleano). `main.dart` lo lee antes de dibujar la primera pantalla para evitar un destello del tema claro.
