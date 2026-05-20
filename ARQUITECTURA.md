# 🏗️ Documentación Técnica: Renderizado de Flutter y Arquitectura

## Tabla de Contenidos
1. [Pipeline de Renderizado de Flutter](#pipeline-de-renderizado)
2. [FlutterView vs Componentes Nativos](#flutterview-vs-componentes-nativos)
3. [Inspección en Layout Inspector](#inspección-en-layout-inspector)
4. [MethodChannel Profundo](#methodchannel-profundo)
5. [Optimizaciones y Performance](#optimizaciones-y-performance)

---

## Pipeline de Renderizado

### Fases del Renderizado en Flutter

```
┌─────────────────────────────────────────────────────────────────────┐
│                        FLUTTER RENDERING PIPELINE                   │
└─────────────────────────────────────────────────────────────────────┘

FASE 1: BUILD (Construcción del Widget Tree)
┌────────────────────────────────────────────────────────────────┐
│ void _handleBuildScheduled() {                                 │
│   // Ejecuta build() de cada widget                           │
│   // Crea un árbol de widgets                                 │
│ }                                                              │
│                                                                │
│ Entrada: Descripción de UI (Dart)                            │
│ Salida: Widget Tree                                           │
└────────────────────────────────────────────────────────────────┘
                            ▼
FASE 2: LAYOUT (Cálculo de Posiciones y Tamaños)
┌────────────────────────────────────────────────────────────────┐
│ void _handleLayout() {                                         │
│   // Calcula size y position de cada widget                   │
│   // Traversa el widget tree                                  │
│   // Aplica constraints                                       │
│ }                                                              │
│                                                                │
│ Entrada: Widget Tree                                          │
│ Salida: Render Tree con tamaño y posición                     │
└────────────────────────────────────────────────────────────────┘
                            ▼
FASE 3: PAINT (Dibujo usando Skia)
┌────────────────────────────────────────────────────────────────┐
│ void _handlePaint() {                                          │
│   // Dibuja cada widget usando Skia Canvas                   │
│   // Crea Layer Tree                                          │
│   // Rasteriza (convierte a píxeles)                         │
│ }                                                              │
│                                                                │
│ Entrada: Render Tree                                          │
│ Salida: Bitmap (imagen en píxeles)                            │
└────────────────────────────────────────────────────────────────┘
                            ▼
FASE 4: COMPOSITE (Composición de Capas)
┌────────────────────────────────────────────────────────────────┐
│ void _handleComposite() {                                      │
│   // Compone las capas (layers)                              │
│   // Aplica transformaciones                                  │
│   // Envía al GPU                                             │
│ }                                                              │
│                                                                │
│ Entrada: Layer Tree                                           │
│ Salida: Comando GPU                                           │
└────────────────────────────────────────────────────────────────┘
                            ▼
FASE 5: RASTER (Renderizado en GPU)
┌────────────────────────────────────────────────────────────────┐
│ En el GPU:                                                     │
│ - Procesa los comandos Skia                                   │
│ - Rasteriza las capas                                         │
│ - Actualiza el framebuffer                                    │
│                                                                │
│ Salida: Imagen renderizada en pantalla                        │
└────────────────────────────────────────────────────────────────┘
```

### Tiempo Total
Idealmente < 16ms (60 FPS)
- Build: ~3-5ms
- Layout: ~2-4ms
- Paint: ~5-8ms
- Composite: ~1-2ms
- GPU Raster: ~2-3ms

---

## FlutterView vs Componentes Nativos

### Arquitectura Android Nativa

```
┌──────────────────────────────────────────────────────────────┐
│                    ANDROID NATIVO                            │
│                    (Componentes Separados)                   │
└──────────────────────────────────────────────────────────────┘

┌─ Activity ────────────────────────────────────┐
│                                                 │
│  ┌─ ViewGroup (LinearLayout) ─────────────┐   │
│  │                                          │   │
│  │  ┌─ Button ──────────────────────────┐  │   │
│  │  │ onClick listener                   │  │   │
│  │  │ Layout: match_parent, 48dp        │  │   │
│  │  │ Componente Android View            │  │   │
│  │  └────────────────────────────────────┘  │   │
│  │                                          │   │
│  │  ┌─ EditText ────────────────────────┐  │   │
│  │  │ onTextChanged listener            │  │   │
│  │  │ Layout: match_parent, wrap        │  │   │
│  │  │ Componente Android View            │  │   │
│  │  └────────────────────────────────────┘  │   │
│  │                                          │   │
│  │  ┌─ RecyclerView ────────────────────┐  │   │
│  │  │ LayoutManager: LinearLayout       │  │   │
│  │  │ Adapter: ListAdapter              │  │   │
│  │  │ onItemClick listener              │  │   │
│  │  │                                   │  │   │
│  │  │  ┌─ ViewHolder ──────────────┐   │  │   │
│  │  │  │ ┌─ TextView ──────────┐   │   │  │   │
│  │  │  │ │ Componente View     │   │   │  │   │
│  │  │  │ └─────────────────────┘   │   │  │   │
│  │  │  │ ┌─ ImageView ────────┐    │   │  │   │
│  │  │  │ │ Componente View     │   │   │  │   │
│  │  │  │ └─────────────────────┘    │   │  │   │
│  │  │  └────────────────────────────┘   │  │   │
│  │  │                                   │  │   │
│  │  └───────────────────────────────────┘  │   │
│  │                                          │   │
│  └──────────────────────────────────────────┘  │
│                                                 │
│  [MÚLTIPLES COMPONENTES ANDROID]               │
│  [CADA UNO CON SU PROPIO CICLO DE VIDA]        │
│  [CADA UNO RENDERIZADO POR ANDROID]            │
│                                                 │
└─────────────────────────────────────────────────┘
```

**Flujo:**
1. Activity crea ViewGroup
2. ViewGroup infla children (XML parsing)
3. Cada View tiene su onMeasure(), onLayout(), onDraw()
4. Android ejecuta medición y renderizado de cada componente
5. Sistema dibuja cada View en Canvas separado

### Arquitectura Flutter

```
┌──────────────────────────────────────────────────────────────┐
│                    FLUTTER                                   │
│                (Un Único Canvas)                             │
└──────────────────────────────────────────────────────────────┘

┌─ FlutterView (Android View) ──────────────────────────────┐
│                                                             │
│  ┌─ Canvas (Skia) ──────────────────────────────────────┐ │
│  │                                                        │ │
│  │  Dibuja TODO:                                        │ │
│  │  ┌────────────────────────────────────────────────┐  │ │
│  │  │ Material 3 AppBar (dibujo vectorial)           │  │ │
│  │  │ - Fondo color primario                         │  │ │
│  │  │ - Sombra (elevation)                           │  │ │
│  │  │ - Texto título                                 │  │ │
│  │  └────────────────────────────────────────────────┘  │ │
│  │                                                        │ │
│  │  ┌────────────────────────────────────────────────┐  │ │
│  │  │ ListView (virtualized rendering)               │  │ │
│  │  │ ┌─ Card 1 (dibujado con Skia)               │  │ │
│  │  │ │ ┌─ Imagen (dibujada)                      │  │ │
│  │  │ │ ├─ Texto título (dibujado)                │  │ │
│  │  │ │ ├─ Texto descripción (dibujado)           │  │ │
│  │  │ │ └─ Chip estado (dibujado)                 │  │ │
│  │  │ └─ (Relleno con Skia)                       │  │ │
│  │  │                                               │  │ │
│  │  │ ┌─ Card 2 (dibujado con Skia)               │  │ │
│  │  │ │ ... (igual que Card 1)                    │  │ │
│  │  │ └─ (Relleno con Skia)                       │  │ │
│  │  │                                               │  │ │
│  │  │ ┌─ Card N (dibujado con Skia)               │  │ │
│  │  │ │ ... (igual que Card 1)                    │  │ │
│  │  │ └─ (Relleno con Skia)                       │  │ │
│  │  └────────────────────────────────────────────────┘  │ │
│  │                                                        │ │
│  │  ┌────────────────────────────────────────────────┐  │ │
│  │  │ FloatingActionButton (dibujado con Skia)       │  │ │
│  │  │ - Fondo color acento                           │  │ │
│  │  │ - Sombra (elevation)                           │  │ │
│  │  │ - Ícono                                        │  │ │
│  │  └────────────────────────────────────────────────┘  │ │
│  │                                                        │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                             │
│  [TODO DIBUJADO EN UN ÚNICO CANVAS]                        │
│  [FLUTTER Engine MANEJA TODA LA LÓGICA]                   │
│  [ANDROID SOLO VE UN VIEW RENDERIZANDO]                   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

**Flujo:**
1. Flutter Engine crea Widget Tree
2. Widget Tree → Render Tree
3. Render Tree se pinta en Canvas único (Skia)
4. Canvas se rasteriza
5. FlutterView muestra la imagen renderizada

---

## Inspección en Layout Inspector

### Paso 1: Abre Android Studio

### Paso 2: Ejecuta la app
```bash
flutter run
```

### Paso 3: Tools → Layout Inspector

### Paso 4: Selecciona el proceso

```
Select a process:
├── com.example.taller3:flutter (debugger)  ← Selecciona esto
└── com.example.taller3:io.flutter.embedding.engine.FlutterService
```

### Paso 5: Vista del Layout

**Verás esto:**

```
DecorView                                          [Pantalla completa]
└── LinearLayout (vertical)                        [Contenedor principal]
    ├── FrameLayout (id=action_bar_container)    [AppBar Android]
    │   └── ActionBarView (id=action_bar)         [Toolbar]
    │
    ├── FrameLayout (id=content)                  [Contenedor contenido]
    │   ├── InputMethodManager (hidden)
    │   └── FlutterView                           ◄── IMPORTANTE
    │       ├── Display (1080x2232)               [Dimensiones]
    │       └── [Canvas Skia - TODO dibujado aquí]
    │
    └── FrameLayout (id=navigationBarBackground) [Navigation bar]
```

### Propiedades de FlutterView

```
Name: FlutterView
Class: io.flutter.embedding.android.FlutterView

Attributes:
├── android:id = 0 (no tiene ID)
├── android:layout_width = match_parent (1080px)
├── android:layout_height = match_parent (2232px)
├── android:fitsSystemWindows = false
├── android:saveEnabled = true
└── android:visibility = visible
```

### Lo que NO verás (A diferencia de Android Nativo)

```
✗ Button (widget Material 3 dibujado, no componente Android)
✗ EditText (TextField dibujado, no componente Android)
✗ RecyclerView (ListView dibujado, no componente Android)
✗ ImageView (Imagen dibujada, no componente Android)
✗ Switch (widget dibujado, no componente Android)
✗ etc.
```

---

## MethodChannel Profundo

### Serialización de Datos

#### Tipos soportados:

| Dart Type | Kotlin Type | JSON |
|-----------|------------|------|
| `null` | `null` | `null` |
| `bool` | `Boolean` | `true/false` |
| `int` | `Int` / `Long` | `123` |
| `double` | `Double` | `1.23` |
| `String` | `String` | `"hello"` |
| `List` | `List` | `[1, 2, 3]` |
| `Map` | `Map` | `{"key": "value"}` |

#### Ejemplo en nuestro código:

**Dart:**
```dart
await platform.invokeMethod('showToast', {
  'mensaje': 'Hola',      // String
  'duracion': 'short',    // String
});
```

**Se serializa a JSON:**
```json
{
  "method": "showToast",
  "args": {
    "mensaje": "Hola",
    "duracion": "short"
  }
}
```

**Se deserializa en Kotlin:**
```kotlin
val mensaje: String? = call.argument("mensaje")       // "Hola"
val duracion: String? = call.argument("duracion")     // "short"
```

### Comunicación Bidireccional

#### Respuesta a Flutter

**Kotlin:**
```kotlin
when (call.method) {
    "showToast" -> {
        Toast.makeText(this, mensaje, duration).show()
        
        // Enviar respuesta a Flutter
        result.success("Toast mostrado")  // ← Éxito
        // o
        result.error("ERROR_CODE", "Mensaje error", null)  // ← Error
        // o
        result.notImplemented()  // ← Método no implementado
    }
}
```

**Dart:**
```dart
try {
    final respuesta = await platform.invokeMethod('showToast', {...});
    print(respuesta);  // "Toast mostrado"
} on PlatformException catch (e) {
    print("Error: ${e.code}");  // "ERROR_CODE"
    print(e.message);  // "Mensaje error"
}
```

### Stack de Comunicación

```
DART CODE (lib/services/native_toast_service.dart)
         │
         │ channel.invokeMethod('showToast', {...})
         │
         ▼
FLUTTER ENGINE (C++)
         │
         │ Serializa argumentos a JSON
         │
         ▼
JNI (Java Native Interface)
         │
         │ Traduce entre C++ y Java/Kotlin
         │ Buffer: args.json → byte[] → Bundle
         │
         ▼
ANDROID FRAMEWORK (Java)
         │
         │ onMethodCall en MainActivityThread
         │
         ▼
KOTLIN CODE (MainActivity.kt)
         │
         │ MethodChannel.setMethodCallHandler { call, result ->
         │   when (call.method) {
         │     "showToast" -> Toast.makeText(...).show()
         │   }
         │ }
         │
         ▼
ANDROID OS
         │
         │ Toast.makeText() registra en WindowManager
         │
         ▼
SISTEMA NOTIFICACIONES ANDROID
         │
         │ Toast aparece flotando en pantalla
         │ (FUERA de FlutterView)
```

---

## Optimizaciones y Performance

### 1. Virtual Rendering (ListView.builder)

**Sin virtualización (ListView):**
```
Si la lista tiene 10,000 items:
- Crea 10,000 widgets
- Mide 10,000 widgets
- Pinta 10,000 widgets
- MEMORIA: 10,000 × tamaño_widget
- PERFORMANCE: ⛔ LENTO
```

**Con virtualización (ListView.builder):**
```
Si la pantalla cabe 5 items:
- Crea 5 widgets (+ 2 buffer = 7)
- Mide 7 widgets
- Pinta 7 widgets
- Cuando scrollea, recicla widgets
- MEMORIA: 7 × tamaño_widget
- PERFORMANCE: ✅ RÁPIDO
```

En nuestro código:
```dart
ListView.builder(
  itemCount: productos.length,  // 1 millón de items
  itemBuilder: (context, index) {
    // Solo se ejecuta para items visibles
    return ProductoCard(producto: productos[index]);
  },
)
```

### 2. Hot Reload

**Normal (Android Nativo):**
1. Cambiar código
2. Recompilar (1-2 minutos)
3. Reinstalar APK
4. Reiniciar app
5. Navegar al estado anterior
⏱️ Tiempo total: **5-10 minutos**

**Flutter Hot Reload:**
1. Cambiar código
2. Presionar 'r' (200ms)
3. App actualizada con estado preservado
⏱️ Tiempo total: **<1 segundo**

### 3. Layers y Opacidad

```dart
// Evita usar Opacity en las cosas de alto redraw
Opacity(opacity: 0.5, child: widget)  // ❌ Caro

// En su lugar, dibuja directamente con color/alpha
Container(
  color: Colors.black.withOpacity(0.5),  // ✅ Barato
  child: widget,
)
```

### 4. Key en Listas

```dart
ListView.builder(
  itemCount: productos.length,
  itemBuilder: (context, index) {
    return ProductoCard(
      key: ValueKey(productos[index].id),  // ✅ Recomendado
      producto: productos[index],
    );
  },
)
```

Sin key, Flutter no puede identificar qué item se movió en la lista.

---

## Performance Profiling

### DevTools en VS Code

```bash
flutter pub global activate devtools
devtools
```

Luego:
```bash
flutter run --profile
```

En el terminal, abre la URL mostrada.

### Panels útiles:

1. **Timeline:** Muestra Build, Layout, Paint en tiempo real
2. **Memory:** Uso de RAM
3. **Performance:** FPS y jank
4. **Logging:** Logs de la app

### Buscar Jank (Frame lento):

Timeline → Buscar frames > 16ms

```
Ideal: 60 FPS = 16.67ms por frame
Si ves 33ms+ → JANK → Tu app siente lenta
```

---

## Debugging avanzado

### Inspeccionar Widget Tree

```dart
// En main.dart
debugPrintBeginFrameBanner = true;
debugPrintEndFrameBanner = true;
```

Verás en console qué se construye cada frame.

### Paint Debugging

```dart
// En material.dart línea 1
import 'package:flutter/material.dart';
void main() {
  debugRepaintRainbowEnabled = true;  // Colorea áreas repintadas
  runApp(const MyApp());
}
```

---

## Comparación: Flutter vs Android Nativo

| Aspecto | Flutter | Android Nativo |
|---------|---------|---------|
| **Componentes** | 1 FlutterView | N Views |
| **Engine** | Flutter Engine (C++) | Android Framework (Java) |
| **Renderizado** | Skia Canvas | Android Canvas |
| **Hot Reload** | ✅ Sí | ❌ No |
| **Compilación** | dart.exe → AOT/JIT | Android Gradle |
| **APK Size** | 15-30MB | Depende |
| **Performance** | Excelente | Excelente |
| **Curva aprendizaje** | Media | Alta |
| **Código** | Dart | Java/Kotlin |

---

**Última actualización:** Mayo 2026
