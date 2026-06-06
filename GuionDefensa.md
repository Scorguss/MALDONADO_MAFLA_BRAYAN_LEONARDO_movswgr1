# Guion de Exposición y Defensa del Proyecto

**Proyecto:** MVP Flutter — Arquitectura Modular con Provider  
**Estudiante:** Maldonado Mafla Brayan Leonardo  
**Duración sugerida:** 12–18 minutos (+ 5 min preguntas)  
**Documento complementario:** [`DefensaPRY.md`](DefensaPRY.md)

---

## Antes de empezar (checklist técnico)

- [ ] App compilada y corriendo: `flutter run -d windows` (o Android)
- [ ] Conexión a internet activa (módulo REST)
- [ ] Terminal limpia sin errores visibles
- [ ] Tener abiertos en el IDE (por si preguntan):
  - `lib/main.dart`
  - `lib/services/post_service.dart`
  - `lib/repositories/encrypted_storage_repository.dart`
  - `pubspec.yaml`

---

## PARTE 0 — Apertura (1 min)

> *"Buenos días/tardes. Presento mi MVP en Flutter que expande un proyecto base agregando dos módulos independientes bajo arquitectura limpia y manejo de estado con Provider.*
>
> *El sistema integra tres capacidades: persistencia dual en runtime, conectividad REST asíncrona contra JSONPlaceholder, y almacenamiento seguro nativo con tres compartimentos diferenciados técnicamente.*
>
> *Todo el código es funcional, compilable y organizado por capas: models, services/repositories, providers y screens."*

**Acción en pantalla:** Mostrar la app abierta en el `HubScreen` con los tres módulos visibles.

---

## PARTE 1 — Requisitos generales cumplidos (2 min)

### 1.1 Dependencias agregadas

> *"Se añadieron las tres dependencias exigidas en `pubspec.yaml`:"*

| Dependencia | Propósito |
|-------------|-----------|
| `http` | Cliente REST para JSONPlaceholder |
| `shared_preferences` | Modo Plano y Modo Reactivo |
| `flutter_secure_storage` | Modo Encriptado (AES nativo) |

**Acción:** Abrir `pubspec.yaml` y señalar las líneas 20–22.

### 1.2 Arquitectura limpia + Provider

> *"Cada módulo respeta la separación de responsabilidades:*
> - *Models: entidades de dominio*
> - *Services/Repositories: acceso a red y almacenamiento*
> - *Providers: estado reactivo con `ChangeNotifier`*
> - *Screens: UI Material 3 que consume el estado via `Consumer`*

**Acción:** Mostrar brevemente la estructura de carpetas en `lib/`.

### 1.3 Inicialización central

> *"En `main.dart` uso `MultiProvider` para registrar los tres providers de forma independiente: `DataProvider`, `PostProvider` y `SecretProvider`. Cada uno gestiona su propio ciclo de vida sin interferir con los demás."*

**Acción:** Abrir `lib/main.dart` y mostrar el bloque `MultiProvider`.

---

## PARTE 2 — Módulo Base: Dual Persistence (2 min)

> *"El MVP original demuestra persistencia dual: SQLite y Hive con conmutación en tiempo de ejecución, sin reiniciar la app."*

### Demo paso a paso

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Tocar **"Dual Persistence (SQLite / Hive)"** | *"Entro al módulo base de CRUD local."* |
| 2 | Crear un item: título + descripción → **Add** | *"Creo un registro en el repositorio activo, SQLite por defecto."* |
| 3 | Verificar que aparece en la lista | *"El `DataProvider` recarga y notifica a la UI via `notifyListeners()`."* |
| 4 | Activar el **Switch** del AppBar (Hive) | *"Invoco `toggleRepository()`: cambio la estrategia de persistencia en runtime."* |
| 5 | Observar lista vacía o distinta | *"SQLite y Hive son almacenes independientes; esto demuestra el patrón Strategy con la interfaz `DataRepository`."* |
| 6 | Crear otro item en Hive | *"Este item vive solo en Hive, no en SQLite."* |
| 7 | Volver a SQLite con el Switch | *"Los datos de SQLite siguen intactos; cada repositorio mantiene su propio universo de datos."* |

### Punto técnico clave (si preguntan)

> *"La abstracción `DataRepository` permite intercambiar `SQLiteRepository` y `HiveRepository` sin tocar la pantalla ni el provider más allá de la referencia activa."*

---

## PARTE 3 — Módulo 1: Conectividad REST (4 min)

> *"Este módulo cumple el requisito de conectividad asíncrona REST contra la Fake API JSONPlaceholder."*

### 3.1 Modelo de datos

> *"El modelo `Post` tiene exactamente los campos exigidos: `id`, `title` y `body`. Implementa `fromJson`, `toJson` y `copyWith` para serialización y edición."*

**Acción:** Abrir `lib/models/post.dart` (opcional, si hay tiempo).

### 3.2 Servicio de red

> *"`PostService` encapsula las peticiones HTTP:*
> - *GET `/posts/{id}` — obtiene un post específico*
> - *PUT `/posts/{id}` — envía el JSON modificado y valida HTTP 200 OK"*

**Acción:** Abrir `lib/services/post_service.dart` y señalar los métodos `fetchPost` y `updatePost`.

### 3.3 Demo en vivo — GET

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Volver al Hub → **"Conectividad REST"** | *"Entro al módulo REST."* |
| 2 | Campo ID = `1` | *"Ingreso un ID numérico."* |
| 3 | Pulsar **"Obtener (GET)"** | *"Se dispara la petición asíncrona. Observen el indicador de progreso."* |
| 4 | **Señalar UI bloqueada durante carga** | *"Requisito UX estricto: mientras la petición está en tránsito, el campo ID, los campos editables y los botones quedan deshabilitados para evitar colisiones."* |
| 5 | Ver título y cuerpo cargados | *"Al recibir HTTP 200, `PostProvider` actualiza el estado y la UI se reconstruye con los datos del post."* |

### 3.4 Demo en vivo — PUT

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Editar el **Título** (ej: agregar `" [Editado]"`) | *"Modifico el contenido en pantalla."* |
| 2 | Pulsar **"Actualizar (PUT)"** | *"Se serializa el `Post` a JSON y se envía via PUT."* |
| 3 | **Señalar UI bloqueada otra vez** | *"Nuevamente se aplican los loading states: nada se puede tocar hasta que termine la petición."* |
| 4 | Ver mensaje verde *"Post X actualizado (HTTP 200 OK)"* | *"Solo ante código 200 se confirma la actualización visual en la tarjeta de estado."* |
| 5 | Mostrar tarjeta **"Estado visual del Post"** | *"El provider sincroniza el modelo con lo que devolvió el servidor."* |

### Checklist de requisitos Módulo 1

- [x] Modelo `Post` con `id`, `title`, `body`
- [x] GET `/posts/{id}` por entrada numérica
- [x] PUT `/posts/{id}` con JSON modificado
- [x] Actualización visual ante HTTP 200 OK
- [x] Loading states: ID, campos editables y botones deshabilitados en tránsito

---

## PARTE 4 — Módulo 3: Almacenamiento Seguro Nativo (5 min)

> *"Este módulo implementa gestión transaccional de secretos. La pantalla NO lista claves abiertas: el usuario debe conocer previamente la llave para recuperar un valor."*

### 4.1 Diseño de la interfaz

> *"La UI incluye:*
> - *Campo **Llave (Key)***
> - *Campo **Valor (Secreto)** — oculto con `obscureText`*
> - *Selector gráfico de compartimento (FilterChips)*
> - *Botones **Guardar** y **Recuperar**"*

**Acción:** Entrar a **"Almacenamiento Seguro Nativo"** y recorrer los elementos visualmente.

### 4.2 Los tres mecanismos diferenciados

> *"Cada compartimento tiene su propio repositorio e implementación técnica distinta:"*

#### A) Modo Plano

> *"Usa `shared_preferences` sin encriptación. Analogía Android: `SharedPreferences` clásico para configuraciones básicas de UI. Prefijo interno: `plain_secret_`."*

#### B) Modo Reactivo

> *"Simula Jetpack DataStore: cache en memoria, escrituras asíncronas que no bloquean el UI thread, y un `StreamController` que emite cambios reactivamente. Persiste un vault JSON en SharedPreferences."*

#### C) Modo Encriptado

> *"Usa `flutter_secure_storage` con `encryptedSharedPreferences: true` en Android, emulando EncryptedSharedPreferences con AES-256 SIV y AES-128 GCM. En iOS usa Keychain."*

**Acción (opcional):** Abrir `lib/repositories/encrypted_storage_repository.dart` y mostrar la configuración `AndroidOptions`.

### 4.3 Demo en vivo — Guardar

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Seleccionar **Modo Plano** | *"Elijo el compartimento plano."* |
| 2 | Llave: `api_key` · Valor: `mi_secreto_123` | *"Ingreso llave y valor."* |
| 3 | Pulsar **Guardar** | *"Se persiste en SharedPreferences y el campo valor se limpia automáticamente, como exige el requisito."* |
| 4 | Confirmar campo valor vacío | *"El secreto ya no está visible en el input."* |

### 4.4 Demo en vivo — Recuperar (existe)

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Llave: `api_key` (valor vacío) | *"Solo necesito la llave; no hay listado de claves en pantalla."* |
| 2 | Pulsar **Recuperar** | *"Busco en el compartimento activo."* |
| 3 | Ver tarjeta azul con el secreto | *"Si existe, se revela en pantalla. El `SecretProvider` notifica via `notifyListeners()`."* |

### 4.5 Demo en vivo — Recuperar (no existe)

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Llave: `clave_inexistente` | *"Pruebo con una llave que no guardé."* |
| 2 | Pulsar **Recuperar** | *"Muestra notificación genérica: 'El secreto solicitado no existe'. No se filtra información extra."* |

### 4.6 Demo en vivo — Modo Encriptado

| Paso | Acción | Qué decir |
|------|--------|-----------|
| 1 | Cambiar a **Modo Encriptado** | *"Cambio de compartimento; cada modo tiene namespace independiente."* |
| 2 | Guardar llave `token_jwt` con un valor | *"Se cifra en disco via Secure Storage."* |
| 3 | Recuperar con la misma llave | *"Demuestra que el cifrado funciona end-to-end."* |
| 4 | Intentar recuperar `api_key` del modo Plano | *"No lo encuentra aquí porque los compartimentos están aislados."* |

### Checklist de requisitos Módulo 3

- [x] UI transaccional sin listar claves abiertas
- [x] Campo Llave + Campo Valor + selector de compartimento
- [x] Modo Plano: `shared_preferences`
- [x] Modo Reactivo: flujos/persistencia asíncrona (DataStore simulado)
- [x] Modo Encriptado: `flutter_secure_storage` (AES nativo)
- [x] Guardar: persiste y limpia campo valor
- [x] Recuperar: revela si existe, notificación genérica si no

---

## PARTE 5 — Provider y reactividad (2 min)

> *"Los tres providers extienden `ChangeNotifier`. Cuando una operación async termina — ya sea una petición HTTP, un guardado o una recuperación — llaman a `notifyListeners()` y los widgets envueltos en `Consumer` se reconstruyen al instante, sin bloquear el hilo principal."*

### Ejemplo verbal del flujo REST

```
Usuario pulsa GET
  → PostProvider.isLoading = true  → UI se bloquea
  → PostService.fetchPost(id)        → HTTP en background
  → PostProvider recibe Post         → notifyListeners()
  → PostProvider.isLoading = false   → UI se desbloquea con datos
```

### Ejemplo verbal del flujo Secretos

```
Usuario pulsa Recuperar
  → SecretProvider.isLoading = true
  → Repositorio activo.retrieve(key)
  → revealedSecret o mensaje de error
  → notifyListeners() → Consumer reconstruye la tarjeta
```

**Acción:** Abrir `lib/providers/post_provider.dart` y señalar `_setLoading` + `notifyListeners()`.

---

## PARTE 6 — Calidad y pruebas (1 min)

> *"El proyecto incluye tests automatizados:*
> - *`repository_switch_test.dart`: verifica aislamiento SQLite/Hive y CRUD en ambos repositorios*
> - *`widget_test.dart`: valida que el Hub muestre los tres módulos*
>
> *Ejecutables con `flutter test`. Todos pasan."*

> *"Si el proyecto se mueve de carpeta, basta con `flutter clean` para regenerar la caché de CMake en Windows."*

---

## PARTE 7 — Cierre (1 min)

> *"En resumen, el MVP cumple:*
> 1. *Arquitectura limpia modular con Provider*
> 2. *REST asíncrono con loading states estrictos*
> 3. *Tres mecanismos de almacenamiento nativo diferenciados técnicamente*
> 4. *Código funcional, sin TODOs, listo para compilar*
>
> *Quedo atento a preguntas."*

---

## Preguntas frecuentes del evaluador — Respuestas preparadas

### "¿Por qué Provider y no Bloc o Riverpod?"
> *"Provider es suficiente para este MVP: bajo boilerplate, integración directa con `Consumer`, y la arquitectura limpia real vive en repositories y services. Escalar a Bloc sería posible sin reescribir la capa de datos."*

### "¿JSONPlaceholder persiste el PUT?"
> *"No persiste realmente, pero responde HTTP 200 con el cuerpo enviado. Eso permite validar serialización, status code y actualización de UI, que es lo evaluable en el flujo."*

### "¿Plano y Reactivo usan el mismo paquete, en qué se diferencian?"
> *"Plano hace lectura/escritura directa clave-valor. Reactivo agrega cache en memoria, Stream reactivo y escritura diferida en microtask, emulando la API no bloqueante de Jetpack DataStore."*

### "¿Es seguro el modo encriptado en producción?"
> *"Sí para tokens y credenciales estándar: usa Keystore en Android e Keychain en iOS. Para secretos de alto valor se recomendaría biometría y rotación de claves."*

### "¿Qué pasa si cambio de compartimento?"
> *"Cada repositorio usa namespace distinto. Un secreto guardado en Plano no aparece en Encriptado aunque la llave sea la misma."*

### "¿Por qué no listan las claves en pantalla?"
> *"Es requisito de diseño: principio de conocimiento previo de la llave, similar a un gestor de contraseñas que no expone el vault completo."*

### "¿Cómo demuestras que la UI no se bloquea?"
> *"Las operaciones son `async/await`. El loading state deshabilita inputs pero el framework sigue renderizando — el `LinearProgressIndicator` es prueba de que el UI thread responde."*

---

## Orden recomendado de demo (resumen rápido)

```
1. HubScreen                    → presentar los 3 módulos
2. Dual Persistence             → CRUD + switch SQLite/Hive
3. REST                         → GET id=1 → editar → PUT → loading states
4. Secretos (Plano)             → guardar → recuperar → llave inexistente
5. Secretos (Encriptado)        → guardar → recuperar → aislamiento
6. (Opcional) Código            → main.dart / post_service / encrypted repo
7. Cierre                       → arquitectura + preguntas
```

---

## Tabla de trazabilidad: requisito → evidencia

| Requisito del enunciado | Dónde se cumple | Cómo demostrarlo |
|-------------------------|-----------------|------------------|
| Dependencias `http`, `shared_preferences`, `flutter_secure_storage` | `pubspec.yaml` | Mostrar archivo |
| Modelo `Post` (id, title, body) | `lib/models/post.dart` | Código o carga GET |
| GET `/posts/{id}` | `PostService.fetchPost` | Demo GET con ID=1 |
| PUT `/posts/{id}` + HTTP 200 | `PostService.updatePost` | Demo PUT + mensaje verde |
| Loading states estrictos | `PostScreen` + `PostProvider.isLoading` | Señalar UI bloqueada en demo |
| UI secretos sin listar claves | `SecretStorageScreen` | Mostrar pantalla vacía de listado |
| Campo Key + Valor + selector | `SecretStorageScreen` | Recorrer UI |
| Modo Plano | `PlainStorageRepository` | Demo guardar/recuperar |
| Modo Reactivo (DataStore) | `ReactiveStorageRepository` | Explicar Stream + cache |
| Modo Encriptado (AES) | `EncryptedStorageRepository` | Demo + código AndroidOptions |
| Botón Guardar limpia valor | `SecretStorageScreen._handleSave` | Demo guardar |
| Botón Recuperar con/sin existencia | `SecretProvider.recoverSecret` | Demo ambos casos |
| Arquitectura limpia modular | Estructura `lib/` | Mostrar carpetas |
| Provider reactivo | `MultiProvider` + `Consumer` | Explicar flujo notifyListeners |
| Código funcional sin TODOs | Proyecto completo | `flutter run` + `flutter test` |

---

*Guion preparado para exposición oral. Practica la demo REST y Secretos al menos una vez antes de la defensa.*
