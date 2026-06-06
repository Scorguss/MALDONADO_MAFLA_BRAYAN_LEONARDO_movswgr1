# DefensaPRY — Documento de Defensa del Proyecto

**Proyecto:** MVP Flutter — Arquitectura Modular con Provider  
**Autor:** Maldonado Mafla Brayan Leonardo  
**Stack:** Flutter 3.x · Dart 3.x · Provider · Android Core  

---

## 1. Objetivo General

Este proyecto demuestra un MVP móvil multi-módulo construido en Flutter bajo **arquitectura limpia** y **manejo de estado reactivo con Provider**. Integra tres capacidades independientes:

| Módulo | Nombre | Tecnología principal |
|--------|--------|----------------------|
| Base | Dual Persistence | SQLite + Hive (runtime switch) |
| 1 | Conectividad REST | `http` + JSONPlaceholder API |
| 3 | Almacenamiento Seguro | `shared_preferences` + `flutter_secure_storage` |

Cada módulo tiene su propia capa de **models → services/repositories → providers → screens**, lo que permite mantener, probar y extender cada funcionalidad de forma aislada.

---

## 2. Arquitectura del Proyecto

```
lib/
├── main.dart                          # Bootstrap + MultiProvider
├── models/
│   ├── item.dart                      # Entidad CRUD (módulo base)
│   ├── post.dart                      # Entidad REST (módulo 1)
│   └── storage_compartment.dart       # Enum de compartimentos (módulo 3)
├── services/
│   ├── native_toast_service.dart      # MethodChannel (módulo base)
│   └── post_service.dart              # Cliente HTTP REST (módulo 1)
├── repositories/
│   ├── data_repository.dart           # Contrato abstracto CRUD
│   ├── sqlite_repository.dart         # Implementación SQLite
│   ├── hive_repository.dart           # Implementación Hive
│   ├── secret_storage_repository.dart # Contrato abstracto secretos
│   ├── plain_storage_repository.dart  # SharedPreferences plano
│   ├── reactive_storage_repository.dart # DataStore simulado
│   └── encrypted_storage_repository.dart # Secure Storage cifrado
├── providers/
│   ├── data_provider.dart             # Estado CRUD dual persistence
│   ├── post_provider.dart             # Estado REST + loading
│   └── secret_provider.dart           # Estado secretos + loading
└── screens/
    ├── hub_screen.dart                # Navegación central
    ├── home_screen.dart               # UI Dual Persistence
    ├── post_screen.dart               # UI REST API
    └── secret_storage_screen.dart     # UI Almacenamiento Seguro
```

### Patrón de capas

```
┌─────────────────────────────────────────┐
│              SCREENS (UI)               │  ← Consumer<Provider>
├─────────────────────────────────────────┤
│           PROVIDERS (Estado)            │  ← ChangeNotifier + notifyListeners()
├─────────────────────────────────────────┤
│     SERVICES / REPOSITORIES (Datos)     │  ← HTTP, SQLite, Hive, Prefs, Secure
├─────────────────────────────────────────┤
│              MODELS (Dominio)           │  ← Post, Item, StorageCompartment
└─────────────────────────────────────────┘
```

**Provider** actúa como capa de presentación reactiva: cuando una operación asíncrona termina, llama a `notifyListeners()` y la UI se reconstruye instantáneamente sin bloquear el hilo principal.

---

## 3. Módulo Base — Dual Persistence (SQLite / Hive)

### Propósito
Demostrar conmutación en tiempo de ejecución entre dos mecanismos de persistencia local sin reiniciar la aplicación.

### Flujo
1. El usuario crea/edita/elimina `Item` (titulo, descripcion).
2. `DataProvider` delega al repositorio activo (`SQLiteRepository` o `HiveRepository`).
3. Un `Switch` en el AppBar invoca `toggleRepository()`, recarga datos y notifica a la UI.

### Decisión técnica
Se usa el patrón **Strategy** mediante la interfaz abstracta `DataRepository`, lo que permite intercambiar implementaciones sin modificar la capa de presentación.

---

## 4. Módulo 1 — Conectividad Asíncrona REST

### API objetivo
`https://jsonplaceholder.typicode.com/posts/`

### Modelo de datos: `Post`
```dart
class Post {
  final int id;
  final String title;
  final String body;
}
```

### Operaciones implementadas

| Método | Endpoint | Comportamiento |
|--------|----------|----------------|
| GET | `/posts/{id}` | Carga un post por ID numérico y lo muestra en campos editables |
| PUT | `/posts/{id}` | Envía JSON modificado; ante HTTP 200 OK actualiza el estado visual |

### Control de estado de carga (requisito UX estricto)

Durante cualquier petición HTTP (`isLoading == true`):

- Campo de ID → **deshabilitado**
- Campos Título y Cuerpo → **deshabilitados**
- Botones GET y PUT → **deshabilitados**
- `LinearProgressIndicator` visible

Esto evita colisiones de peticiones concurrentes y garantiza consistencia visual.

### Flujo de datos

```
PostScreen → PostProvider.fetchPost(id)
           → PostService.fetchPost(id)  [GET HTTP]
           → Post.fromJson()
           → notifyListeners()
           → UI reconstruida con datos + campos habilitados
```

---

## 5. Módulo 3 — Almacenamiento Seguro Nativo

### Principio de diseño
La pantalla **no lista claves abiertas**. El usuario debe **conocer previamente la llave** para recuperar un secreto. Esto emula un modelo transaccional de gestión de credenciales.

### Compartimentos de persistencia

#### A) Modo Plano — `PlainStorageRepository`
- **Paquete:** `shared_preferences`
- **Uso:** Configuraciones básicas de UI sin encriptación
- **Mecanismo:** Escritura/lectura directa con prefijo `plain_secret_`
- **Analogía Android:** `SharedPreferences` clásico

#### B) Modo Reactivo — `ReactiveStorageRepository`
- **Paquete:** `shared_preferences` + `StreamController`
- **Uso:** Simula Jetpack **DataStore** con persistencia reactiva
- **Mecanismo:**
  - Cache en memoria (`Map<String, String>`)
  - Escrituras asíncronas con `Future.delayed(Duration.zero)` para ceder el hilo
  - `Stream<Map<String, String>>` emite cambios sin bloquear el UI thread
  - Serialización JSON del vault completo en disco
- **Analogía Android:** `DataStore<Preferences>` con flujos reactivos

#### C) Modo Encriptado — `EncryptedStorageRepository`
- **Paquete:** `flutter_secure_storage`
- **Uso:** Secretos sensibles cifrados en disco
- **Mecanismo:**
  - Android: `encryptedSharedPreferences: true` → AES-256 SIV + AES-128 GCM
  - iOS: Keychain con `first_unlock`
- **Analogía Android:** `EncryptedSharedPreferences`

### Comportamiento de botones

| Botón | Acción |
|-------|--------|
| **Guardar** | Persiste llave + valor en el compartimento seleccionado y **limpia el campo valor** |
| **Recuperar** | Lee por llave en el compartimento seleccionado; si existe revela el secreto; si no, muestra notificación genérica de inexistencia |

### Estados reactivos
`SecretProvider` expone `isLoading`, `revealedSecret`, `statusMessage` e `isError`. La UI usa `Consumer<SecretProvider>` para reaccionar en tiempo real a guardados y recuperaciones.

---

## 6. Dependencias agregadas

```yaml
http: ^1.2.2                  # Cliente HTTP para REST
shared_preferences: ^2.3.3    # Persistencia plana y reactiva
flutter_secure_storage: ^9.2.4 # Cifrado nativo AES
provider: ^6.1.5              # Manejo de estado (ya existente)
```

---

## 7. Inicialización de la aplicación

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  await Hive.initFlutter();

  final dataProvider = DataProvider();
  await dataProvider.initRepositories();

  final secretProvider = SecretProvider();
  await secretProvider.init();

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: dataProvider),
      ChangeNotifierProvider(create: (_) => PostProvider()),
      ChangeNotifierProvider.value(value: secretProvider),
    ],
    child: const MyApp(),
  ));
}
```

`HubScreen` es el punto de entrada que navega a cada módulo independiente.

---

## 8. Preguntas frecuentes de defensa

### ¿Por qué Provider y no Bloc/Riverpod?
Provider es suficiente para este MVP: expone estado mutable con `ChangeNotifier`, integración nativa con `Consumer` y bajo boilerplate. La arquitectura limpia se mantiene en las capas inferiores.

### ¿Por qué JSONPlaceholder para PUT si no persiste realmente?
JSONPlaceholder simula respuestas HTTP 200 con el cuerpo enviado, lo que permite validar el flujo completo: serialización JSON, envío PUT, verificación de status code y actualización de UI.

### ¿Cómo se diferencia técnicamente Plano vs Reactivo si ambos usan shared_preferences?
- **Plano:** acceso directo clave-valor, síncrono en espíritu, sin flujos.
- **Reactivo:** cache + Stream + escritura diferida en microtask, emulando la API reactiva de DataStore.

### ¿El modo encriptado es seguro en producción?
`flutter_secure_storage` con `encryptedSharedPreferences: true` usa el Keystore de Android. Es adecuado para tokens y credenciales. Para secretos de alto valor, considerar rotación de claves y biometría adicional.

### ¿Qué pasa si el usuario cambia de compartimento?
Cada compartimento tiene su propio namespace (`plain_secret_`, vault JSON reactivo, `enc_secret_`). Los secretos son independientes entre modos.

---

## 9. Guía de demostración en vivo

1. **Hub** → Abrir app, mostrar los 3 módulos disponibles.
2. **REST** → ID=1 → GET → editar título → PUT → verificar mensaje HTTP 200 y tarjeta actualizada. Durante la carga, mostrar campos deshabilitados.
3. **Secretos** → Modo Plano → Guardar `api_key` / `abc123` → limpiar valor → Recuperar con misma llave.
4. **Secretos** → Modo Encriptado → Guardar otra llave → Recuperar → Intentar llave inexistente → ver mensaje genérico.
5. **Dual Persistence** → Crear item → cambiar SQLite/Hive → verificar persistencia independiente.

---

## 10. Conclusión

El proyecto cumple los requisitos de:

- Arquitectura limpia modular (models, services/repositories, providers, screens)
- Provider reactivo sin caídas de proceso
- REST asíncrono con loading states estrictos
- Tres mecanismos de almacenamiento diferenciados técnicamente
- UI transaccional de secretos sin listado de claves
- Código funcional, compilable, sin TODOs ni código ficticio
