# taller3 — MVP Flutter Arquitectura Modular

Aplicación Flutter multi-módulo que demuestra **arquitectura limpia**, **manejo de estado con Provider** y tres capacidades independientes: persistencia dual en runtime, conectividad REST asíncrona y almacenamiento seguro nativo.

## Módulos

| Módulo | Pantalla | Descripción |
|--------|----------|-------------|
| **Base** | `HomeScreen` | CRUD con conmutación SQLite ↔ Hive en tiempo de ejecución |
| **1 — REST** | `PostScreen` | GET/PUT contra [JSONPlaceholder](https://jsonplaceholder.typicode.com/posts/) con bloqueo de UI durante carga |
| **3 — Secretos** | `SecretStorageScreen` | Gestión transaccional de secretos en tres compartimentos nativos |

La navegación central está en `HubScreen`.

## Arquitectura

```
models/  →  services/ & repositories/  →  providers/  →  screens/
```

- **Models:** entidades de dominio (`Post`, `Item`, `StorageCompartment`)
- **Services/Repositories:** acceso a red, SQLite, Hive, SharedPreferences, Secure Storage
- **Providers:** estado reactivo con `ChangeNotifier` + `notifyListeners()`
- **Screens:** UI Material 3 consumiendo providers via `Consumer`

Documentación de defensa académica: [`DefensaPRY.md`](DefensaPRY.md)

## Dependencias principales

```yaml
provider: ^6.1.5
http: ^1.2.2
shared_preferences: ^2.3.3
flutter_secure_storage: ^9.2.4
sqflite / hive          # módulo base
```

## Requisitos

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android Studio / VS Code con extensión Flutter

## Instalación y ejecución

```bash
flutter pub get
flutter run
```

Para Android:

```bash
flutter run -d android
```

## Estructura de archivos (nuevos módulos)

```
lib/
├── models/
│   ├── post.dart
│   └── storage_compartment.dart
├── services/
│   └── post_service.dart
├── repositories/
│   ├── secret_storage_repository.dart
│   ├── plain_storage_repository.dart
│   ├── reactive_storage_repository.dart
│   └── encrypted_storage_repository.dart
├── providers/
│   ├── post_provider.dart
│   └── secret_provider.dart
└── screens/
    ├── hub_screen.dart
    ├── post_screen.dart
    └── secret_storage_screen.dart
```

## Módulo 1 — REST API

- Modelo `Post` con campos `id`, `title`, `body`
- `GET /posts/{id}` — carga post editable por ID numérico
- `PUT /posts/{id}` — envía JSON modificado; ante HTTP 200 actualiza la UI
- Durante peticiones HTTP: campos de texto y botones **deshabilitados** + indicador de progreso

## Módulo 3 — Almacenamiento Seguro

Tres compartimentos diferenciados:

| Modo | Implementación | Uso |
|------|----------------|-----|
| **Plano** | `shared_preferences` | Configuraciones UI sin cifrado |
| **Reactivo** | `shared_preferences` + Stream | Simula Jetpack DataStore (no bloquea UI thread) |
| **Encriptado** | `flutter_secure_storage` | AES nativo (EncryptedSharedPreferences en Android) |

- **Guardar:** persiste llave + valor y limpia el campo secreto
- **Recuperar:** requiere conocer la llave; revela el valor o muestra notificación de inexistencia
- No se listan claves en pantalla (principio de conocimiento previo)

## Documentación adicional

- [`DefensaPRY.md`](DefensaPRY.md) — documento de defensa del proyecto
- [`ARQUITECTURA.md`](ARQUITECTURA.md) — pipeline de renderizado Flutter y MethodChannel
- [`GUIA_COMPILACION.md`](GUIA_COMPILACION.md) — guía de compilación
- [`TALLER_README.md`](TALLER_README.md) — contexto del taller académico

## Licencia

Proyecto académico — uso educativo.
