# 📱 Taller Académico: Flutter y Arquitectura Móvil - EPN

## 🎯 Objetivo del Taller

Este taller tiene como objetivo demostrar **cómo Flutter renderiza interfaces sin usar componentes nativos de Android**, y cómo se comunica con código nativo Android usando **MethodChannel**.

---

## 📚 Conceptos Clave a Aprender

### 1️⃣ FLUTTER NO UTILIZA COMPONENTES NATIVOS

Cuando desarrollas en Flutter, **NO usas**:
- `android.widget.Button`
- `android.widget.EditText`
- `android.widget.RecyclerView`
- `android.widget.ImageView`
- `android.widget.ToggleButton`

En su lugar, **Flutter DIBUJA todo usando Skia** (motor gráfico):

```
┌────────────────────────────────────────────┐
│  Flutter Application (Dart)                │
│  ┌──────────────────────────────────────┐  │
│  │ Widgets (Material 3)                 │  │
│  │ - Buttons, TextFields, Cards, etc.   │  │
│  └─────────────────┬────────────────────┘  │
│                    │                        │
│                    ▼                        │
│  ┌──────────────────────────────────────┐  │
│  │ Flutter Engine (C++)                 │  │
│  │ - Layout & Rendering                 │  │
│  └─────────────────┬────────────────────┘  │
│                    │                        │
│                    ▼                        │
│  ┌──────────────────────────────────────┐  │
│  │ Skia / Impeller Graphics Engine      │  │
│  │ - Dibuja píxeles en 2D               │  │
│  └─────────────────┬────────────────────┘  │
│                    │                        │
│                    ▼                        │
│  ┌──────────────────────────────────────┐  │
│  │ FlutterView (Android View)           │  │
│  │ - UN ÚNICO componente Android        │  │
│  │ - Todo se dibuja aquí                │  │
│  └──────────────────────────────────────┘  │
└────────────────────────────────────────────┘
```

### 2️⃣ COMPARACIÓN: ANDROID NATIVO vs FLUTTER

#### ANDROID NATIVO (Java/Kotlin):
```
┌─────────────────────────────┐
│ Activity / Fragment         │
│ ├── LinearLayout             │
│ │   ├── Button               │
│ │   ├── EditText             │
│ │   ├── RecyclerView         │
│ │   └── ImageView            │
│ ├── FrameLayout              │
│ │   └── another views...     │
│ └── (Múltiples componentes)  │
└─────────────────────────────┘
```

Cada elemento es un **componente Android real** que el sistema operativo renderiza.

#### FLUTTER:
```
┌─────────────────────────────┐
│ FlutterView                 │
│ ├── Canvas (Skia)            │
│ │   ├── Botón (dibujado)     │
│ │   ├── Campo texto (dibujado)
│ │   ├── Lista (dibujada)     │
│ │   ├── Imagen (dibujada)    │
│ │   └── etc.                 │
│ └── (Todo dibujado)          │
└─────────────────────────────┘
```

**TODO se dibuja en un Canvas único**, no hay componentes separados.

### 3️⃣ IMPACTO EN LAYOUT INSPECTOR

Cuando abres **Layout Inspector** en Android Studio:

**Con Android Nativo:**
```
├── Activity
│   ├── Button
│   ├── EditText
│   ├── RecyclerView
│   │   ├── ViewHolder
│   │   │   ├── TextView
│   │   │   └── ImageView
│   │   └── ViewHolder
│   └── etc.
```

**Con Flutter:**
```
├── FlutterView
│   └── Canvas (Skia)
│       └── [Todo aquí es dibujado, no hay estructura de componentes]
```

---

## 🔄 MethodChannel: Comunicación Flutter ↔ Android

### ¿Por qué necesitamos MethodChannel?

Flutter renderiza su propia UI, pero necesita acceder a funciones del sistema Android:

- 📷 Cámara
- 📍 GPS / Location
- 🔋 Sensores
- 🔊 Audio
- 📞 Contactos
- 📢 **Toast** ← Lo que usamos en este taller

### Flujo de Comunicación

```
FLUTTER (Dart)                          ANDROID (Kotlin)
──────────────                          ────────────────

NativeToastService
  .mostrarToastNativo(
    mensaje: 'Hola'
  )
     │
     │ channel.invokeMethod(
     │   'showToast',
     │   {'mensaje': 'Hola', 'duracion': 'short'}
     │ )
     │
     ▼ (Serializa a JSON + JNI)
     
                            ─────────────────────────────→
                                                  MethodChannel
                                                  MainActivity.kt
                                                  
                                                  setMethodCallHandler { call, result ->
                                                    when (call.method) {
                                                      "showToast" -> {
                                                        Toast.makeText(
                                                          context,
                                                          mensaje,
                                                          duration
                                                        ).show()
                                                      }
                                                    }
                                                  }
                                                  
                                                  │
                                                  ▼
                                                  Toast aparece
                                                  en pantalla
```

### Diferencia: SnackBar vs Toast

| Aspecto | SnackBar (Flutter) | Toast (Android Nativo) |
|---------|-------|--------|
| **Dónde se renderiza** | Dentro de FlutterView | En la capa del sistema Android |
| **Motor gráfico** | Skia (Flutter) | Android Canvas |
| **Control desde Dart** | ✅ Total control | ❌ No se puede controlar |
| **Apariencia** | Diseño Material 3 | Estilo Android nativo |
| **Duración** | Configurable | Fija (2s o 3.5s) |
| **Ubicación en pantalla** | Fija (inferior/superior) | Flota sobre la app |

---

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                          # Aplicación principal + Material 3 + explicaciones
├── models/
│   ├── producto.dart                  # Modelo de datos
│   └── producto_service.dart          # Gestión de estado (en memoria)
├── screens/
│   ├── lista_productos_screen.dart    # Pantalla de listado (READ)
│   └── formulario_producto_screen.dart# Pantalla de formulario (CREATE/UPDATE)
├── widgets/
│   └── producto_card.dart             # Widget reutilizable de tarjeta
└── services/
    └── native_toast_service.dart      # MethodChannel para Toast nativo

android/
└── app/src/main/kotlin/com/example/taller3/
    └── MainActivity.kt                # MethodChannel handler (Kotlin)
```

---

## 🚀 Guía de Ejecución

### Requisitos Previos

- ✅ Flutter SDK instalado
- ✅ Android SDK configurado
- ✅ Un dispositivo emulador o físico conectado

### Pasos para Ejecutar

**1. Clonar / Abrir el proyecto**
```bash
cd taller3
```

**2. Descargar dependencias**
```bash
flutter pub get
```

**3. Compilar y ejecutar**
```bash
flutter run
```

O para debug más detallado:
```bash
flutter run -v
```

**4. Ejecutar en release (más rápido)**
```bash
flutter run --release
```

---

## 🎨 Componentes Flutter Utilizados

### 1️⃣ TextField (NO es EditText de Android)

**En Flutter:**
```dart
TextField(
  controller: controller,
  decoration: InputDecoration(
    hintText: 'Ingresa el nombre',
    prefixIcon: Icon(Icons.shopping_bag),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
)
```

**En Android Nativo sería:**
```xml
<EditText
    android:id="@+id/nameField"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:hint="Ingresa el nombre"
    android:drawableLeft="@drawable/ic_shopping_bag"
/>
```

El **TextField de Flutter se renderiza por Skia**, no es un EditText de Android.

### 2️⃣ ListView.builder (NO es RecyclerView)

**En Flutter:**
```dart
ListView.builder(
  itemCount: productos.length,
  itemBuilder: (context, index) {
    return ProductoCard(producto: productos[index]);
  },
)
```

**En Android Nativo sería:**
```xml
<RecyclerView
    android:id="@+id/recyclerView"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
/>
```

El **ListView.builder de Flutter se renderiza por Skia**, no es un RecyclerView de Android.

### 3️⃣ Switch (NO es ToggleButton de Android)

**En Flutter:**
```dart
Switch(
  value: activo,
  onChanged: (valor) {
    setState(() { activo = valor; });
  },
)
```

**En Android Nativo sería:**
```xml
<Switch
    android:id="@+id/toggleSwitch"
    android:layout_width="wrap_content"
    android:layout_height="wrap_content"
/>
```

El **Switch de Flutter se renderiza por Skia**, no es un Switch de Android.

### 4️⃣ showDatePicker (Flutter Dialog)

**En Flutter:**
```dart
final date = await showDatePicker(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(2020),
  lastDate: DateTime.now(),
);
```

**Material Design Spec recomienda en Android:**
```kotlin
// MaterialDatePicker (Google Material Components)
val builder = MaterialDatePicker.Builder.datePicker()
builder.setSelection(MaterialDatePicker.todayInUtcMilliseconds())
val picker = builder.build()
picker.show(supportFragmentManager, "DATE_PICKER")
```

El **showDatePicker de Flutter se renderiza por Skia**, es un dialog Flutter, no un dialog Android nativo.

---

## 📊 Funcionalidades Implementadas

### ✅ READ (Listado)
- [x] ListView.builder con scroll eficiente
- [x] Material 3 Cards con elevación
- [x] Imagen, título, descripción, estado
- [x] Click en tarjeta para editar
- [x] Long press para eliminar

### ✅ CREATE (Crear)
- [x] Formulario con TextField
- [x] Switch para estado
- [x] DatePicker para fecha
- [x] Validación de campos
- [x] SnackBar de confirmación (Flutter)
- [x] Toast nativo (Android via MethodChannel)

### ✅ UPDATE (Editar)
- [x] Carga de datos existentes
- [x] Modificación de campos
- [x] Actualización en memoria
- [x] SnackBar de confirmación
- [x] Toast nativo

### ✅ DELETE (Eliminar)
- [x] AlertDialog de confirmación
- [x] Eliminación de lista
- [x] SnackBar de confirmación (Flutter)
- [x] Toast nativo (Android)

### ✅ MethodChannel
- [x] Canal "native.toast"
- [x] Comunicación Flutter → Android
- [x] Ejecución de Toast.makeText()
- [x] Manejo de errores

---

## 🔍 Inspección en Android Studio Layout Inspector

### Pasos para inspeccionar:

**1. Abre Android Studio**

**2. Ejecuta la app:**
```bash
flutter run
```

**3. En Android Studio, ve a: Tools > Layout Inspector**

**4. Selecciona el proceso `com.example.taller3`**

**5. Verás la jerarquía de vistas:**

```
├── FrameLayout (root)
│   ├── LinearLayout
│   │   └── FlutterView  ◄── TODO AQUÍ
│   │       └── (Canvas dibujado por Skia)
│   │           ├── AppBar (dibujado)
│   │           ├── ListView (dibujado)
│   │           │   ├── Card 1 (dibujado)
│   │           │   ├── Card 2 (dibujado)
│   │           │   └── Card N (dibujado)
│   │           └── FloatingActionButton (dibujado)
│   └── Toast (componente Android real)
│       └── Aparece cuando invocas NativeToastService
```

### Diferencia Notable:

**En una app Android Nativa verías:**
```
├── Button
├── EditText
├── RecyclerView
│   ├── ViewHolder
│   │   ├── TextView
│   │   ├── ImageView
│   │   └── etc.
├── Switch
└── DatePicker
```

**En Flutter solo ves:**
```
├── FlutterView
│   └── (Todo dibujado internamente)
```

---

## 🔧 Detalles Técnicos: MethodChannel

### Archivo: `lib/services/native_toast_service.dart`

```dart
class NativeToastService {
  static const platform = MethodChannel('native.toast');
  
  static Future<void> mostrarToastNativo({
    required String mensaje,
    String duracion = 'short',
  }) async {
    try {
      // Invoca el método 'showToast' en Kotlin
      await platform.invokeMethod('showToast', {
        'mensaje': mensaje,
        'duracion': duracion,
      });
    } on PlatformException catch (e) {
      print("Error: ${e.message}");
    }
  }
}
```

**Lo que pasa internamente:**

1. `invokeMethod()` serializa los argumentos a JSON
2. Viaja a través de JNI (Java Native Interface)
3. Llega al handler en MainActivity.kt
4. Se ejecuta `Toast.makeText(...).show()`
5. El Toast aparece en pantalla

### Archivo: `android/app/src/main/kotlin/com/example/taller3/MainActivity.kt`

```kotlin
override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    
    MethodChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        "native.toast"
    ).setMethodCallHandler { call, result ->
        when (call.method) {
            "showToast" -> {
                val mensaje: String? = call.argument("mensaje")
                val duracion: String? = call.argument("duracion")
                
                if (mensaje != null) {
                    val duracionMs = if (duracion == "long") {
                        Toast.LENGTH_LONG
                    } else {
                        Toast.LENGTH_SHORT
                    }
                    
                    // ◄-- AQUÍ SE EJECUTA EL CÓDIGO NATIVO
                    Toast.makeText(this, mensaje, duracionMs).show()
                    
                    result.success("Toast mostrado")
                } else {
                    result.error("MISSING_PARAMS", "...", null)
                }
            }
            else -> result.notImplemented()
        }
    }
}
```

---

## 📈 Arquitectura de Estado

```
ProductoService (ChangeNotifier)
│
├── _productos: List<Producto>  (datos en memoria)
│
├── crearProducto()
├── actualizarProducto()
├── eliminarProducto()
├── obtenerPorId()
└── notifyListeners()
     │
     └── (Notifica a widgets que lo escuchan)
         │
         ├── ListaProductosScreen
         ├── FormularioProductoScreen
         └── ProductoCard
```

**¿Por qué ChangeNotifier?**

- ✅ Simple, sin overengineering
- ✅ No requiere librerías externas complejas
- ✅ Suficiente para un taller educativo
- ✅ Demuestra cómo funciona la reactividad

---

## 📝 Flujo de Datos Completo: Crear Producto

```
1. Usuario toca FAB "Crear"
   └── Navigator.push(FormularioProductoScreen)

2. Usuario llena el formulario
   └── TextFields con controllers

3. Usuario toca "Crear"
   └── _guardarProducto()

4. Validación de campos
   └── if (nombre.isEmpty) ...

5. Obtener ProductoService
   └── Provider.of<ProductoService>(context, listen: false)

6. Llamar productoService.crearProducto()
   └── Agrega a _productos
   └── notifyListeners()

7. SnackBar de confirmación (Flutter)
   └── ScaffoldMessenger.showSnackBar()

8. Toast nativo (Android via MethodChannel)
   └── NativeToastService.mostrarToastCorto()
   └── channel.invokeMethod('showToast', ...)
   └── MainActivity.kt recibe
   └── Toast.makeText(...).show()

9. Pop de la pantalla
   └── Navigator.pop(context)

10. ListaProductosScreen se reconstruye
    └── Consumer<ProductoService> rebuild
    └── ListView.builder reconstruye
    └── Nuevo producto aparece en lista
```

---

## 🎓 Lecciones Académicas Clave

### ✅ Lección 1: Renderizado sin Componentes Nativos
- Flutter dibuja **TODO** usando Skia
- FlutterView es el **ÚNICO** componente Android visible
- No importa que tengas 100 widgets, Android solo ve 1 FlutterView

### ✅ Lección 2: Performance
- Flutter virtualiza el rendering (renderiza solo lo visible)
- ListView.builder = RecyclerView en Flutter
- Mejor performance que inflate XML en Android nativo

### ✅ Lección 3: Comunicación Nativa
- MethodChannel = puente entre Dart y Kotlin
- Serialización automática a JSON
- JNI maneja la comunicación de bajo nivel

### ✅ Lección 4: Material 3
- Widgets de Flutter implementan Material 3
- Colores, tipografía, componentes estandarizados
- Responsivo de manera predeterminada

### ✅ Lección 5: Hot Reload
```bash
# Cambiar código en editor
# Presionar 'r' en terminal
# App se actualiza en <1 segundo sin perder estado
flutter run
# r = Hot Reload (mantiene estado)
# R = Hot Restart (reinicia app)
```

---

## 🐛 Troubleshooting

### Error: `MethodChannel` no funciona

**Solución:**
- Verifica que el nombre del canal en Flutter = Android: `"native.toast"`
- Asegúrate de que el MainActivity.kt tiene el handler configurado
- Ejecuta `flutter clean && flutter pub get && flutter run`

### Error: Toast no aparece

**Solución:**
- Verifica que la API de Toast sea >= API 21
- En emulador, asegúrate que está ejecutando con Google APIs

### Error: Compilación fallida

**Solución:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

---

## 📚 Referencias y Recursos

### Documentación Oficial

- [Flutter Documentation](https://flutter.dev/docs)
- [Flutter Material 3](https://flutter.dev/docs/release/breaking-changes/material-3-migration)
- [MethodChannel Documentation](https://flutter.dev/docs/development/platform-integration/platform-channels)
- [Skia Graphics Engine](https://skia.org/)

### Conceptos Relacionados

- **Hot Reload**: Recarga de código sin reiniciar app
- **Virtual Rendering**: Render solo lo visible en pantalla
- **JNI (Java Native Interface)**: Puente C++/Java
- **Dart VM**: Máquina virtual para ejecutar Dart

---

## 👨‍🏫 Notas para el Docente

### Demostración en Clase

1. **Muestra Layout Inspector:**
   - Abre Layout Inspector y ve FlutterView
   - Contrasta con una app Android nativa

2. **Usa Hot Reload:**
   - Modifica un color en main.dart
   - Presiona 'r' en terminal
   - La app se actualiza sin perder estado

3. **Prueba MethodChannel:**
   - Crea un producto
   - Muestra que aparecen 2 notificaciones:
     - SnackBar (Flutter, dentro de FlutterView)
     - Toast (Android, fuera de FlutterView)

4. **Inspecciona el Código:**
   - Abre NativeToastService (Dart)
   - Abre MainActivity (Kotlin)
   - Muestra cómo se comunican

---

## ✍️ Conclusiones

### Lo que aprendimos:

1. **Flutter NO usa componentes Android nativos**, renderiza su propia UI
2. **FlutterView es el único componente Android** que se ve
3. **Skia dibuja todo** (botones, textos, imágenes, etc.)
4. **MethodChannel permite comunicación** con código nativo
5. **Material 3 es el estándar de diseño** moderno

### Próximos Pasos:

- ✅ Agregar persistencia (SQLite / Hive)
- ✅ Integrar API REST (Dio / http)
- ✅ Agregar autenticación (Firebase)
- ✅ Usar BLoC Pattern para estado complejo
- ✅ Escribir tests unitarios e integración

---

**Autor:** Taller Académico EPN  
**Fecha:** Mayo 2026  
**Materia:** Aplicaciones Móviles  
**Nivel:** Intermedio-Avanzado
