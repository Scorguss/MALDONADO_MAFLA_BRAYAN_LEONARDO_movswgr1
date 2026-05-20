# 🔄 MethodChannel: Guía Detallada

## ¿Qué es MethodChannel?

**MethodChannel** es un mecanismo de comunicación bidireccional entre Flutter (Dart) y plataformas nativas (Android/iOS).

Permite que el código Dart llame métodos implementados en Kotlin (Android) o Swift (iOS).

---

## Arquitectura

```
        LADO FLUTTER (Dart)                  LADO ANDROID (Kotlin)
        ═══════════════════════              ════════════════════════

    NativeToastService
            │
            │ invokeMethod()
            │
    MethodChannel("native.toast")
            │
            │ Serializa a JSON
            │ Envia vía JNI
            ▼
        ┌─────────────────────────────────────────┐
        │    FLUTTER ENGINE (C++)                 │
        │    ├── Dart VM                          │
        │    ├── Flutter Platform Channel         │
        │    └── JNI Bridge                       │
        └──────────────────┬──────────────────────┘
                           │
                           │ JNI (Java Native Interface)
                           │ Binary Messenger Protocol
                           │
                           ▼
        ┌──────────────────────────────────────────────┐
        │    ANDROID RUNTIME (Java/Kotlin)           │
        │                                              │
        │    MainActivity.kt                           │
        │    MethodChannel(...).setMethodCallHandler   │
        │    {                                         │
        │      when (call.method) {                   │
        │        "showToast" -> {                     │
        │          Toast.makeText(...)                │
        │          result.success(...)                │
        │        }                                    │
        │      }                                      │
        │    }                                        │
        │                                              │
        └──────────────────────────────────────────────┘
```

---

## Implementación Paso a Paso

### PASO 1: Lado Dart (Flutter)

**Archivo: `lib/services/native_toast_service.dart`**

```dart
import 'package:flutter/services.dart';

class NativeToastService {
  /// 1. DECLARAR EL CANAL
  /// El nombre debe ser único y consistente
  /// Formato recomendado: "com.empresa.app.canalNombre"
  static const platform = MethodChannel('native.toast');

  /// 2. CREAR MÉTODO PÚBLICO
  static Future<void> mostrarToastNativo({
    required String mensaje,
    String duracion = 'short',
  }) async {
    try {
      /// 3. INVOCAR MÉTODO EN ANDROID
      /// Parámetros:
      /// - 'showToast': nombre del método a ejecutar
      /// - {...}: argumentos como Map<String, dynamic>
      await platform.invokeMethod('showToast', {
        'mensaje': mensaje,
        'duracion': duracion,
      });
    } on PlatformException catch (e) {
      /// 4. MANEJAR ERRORES
      print("Error al mostrar Toast nativo");
      print("Código: ${e.code}");
      print("Mensaje: ${e.message}");
    }
  }
}
```

#### ¿Qué sucede internamente?

1. **invokeMethod()** serializa los argumentos a JSON:
```json
{
  "mensaje": "Producto creado",
  "duracion": "short"
}
```

2. **Flutter Engine** empaqueta el JSON en un buffer

3. **JNI** traduce C++ → Java/Kotlin:
   - Convierte el buffer en una estructura entendible por Android
   - Enrutador al handler correcto

4. **Android Runtime** deserializa y ejecuta

---

### PASO 2: Lado Android (Kotlin)

**Archivo: `android/app/src/main/kotlin/com/example/taller3/MainActivity.kt`**

```kotlin
package com.example.taller3

import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /// 1. DECLARAR LA CONSTANTE DEL CANAL
    /// Debe ser IDÉNTICO a en Dart
    private val CHANNEL = "native.toast"

    /// 2. CONFIGURAR EL CANAL EN configureFlutterEngine
    /// Este método se ejecuta cuando Flutter Engine está listo
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        /// 3. CREAR EL METHODCHANNEL
        /// Parámetros:
        /// - flutterEngine.dartExecutor.binaryMessenger: comunicador binario
        /// - CHANNEL: nombre del canal
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                /// 4. MANEJAR LLAMADAS ENTRANTES
                when (call.method) {
                    /// Este método se ejecuta cuando Dart invoca "showToast"
                    "showToast" -> {
                        /// 5. EXTRAER ARGUMENTOS
                        val mensaje: String? = call.argument("mensaje")
                        val duracion: String? = call.argument("duracion")

                        /// 6. VALIDAR ARGUMENTOS
                        if (mensaje != null) {
                            /// 7. EJECUTAR CÓDIGO NATIVO
                            val duracionMs = if (duracion == "long") {
                                Toast.LENGTH_LONG
                            } else {
                                Toast.LENGTH_SHORT
                            }

                            // ◄── AQUÍ SUCEDE LA MAGIA
                            // Toast es un componente Android nativo real
                            Toast.makeText(
                                this,              // Context
                                mensaje,           // Mensaje
                                duracionMs         // Duración
                            ).show()

                            /// 8. RESPONDER A FLUTTER
                            result.success("Toast mostrado correctamente")
                        } else {
                            /// 9. REPORTAR ERROR A FLUTTER
                            result.error(
                                "MISSING_PARAMS",
                                "Parámetro 'mensaje' es requerido",
                                null
                            )
                        }
                    }
                    /// Método no implementado
                    else -> result.notImplemented()
                }
            }
    }
}
```

---

## Tipos de Respuesta

### 1️⃣ Éxito

**Kotlin:**
```kotlin
result.success("Todo bien")
// o
result.success(mapOf("status" to "ok", "id" to 123))
// o
result.success(null)  // Sin datos de retorno
```

**Dart:**
```dart
try {
    final respuesta = await platform.invokeMethod('showToast', {...});
    print(respuesta);  // "Todo bien"
} on PlatformException catch (e) {
    // No llega aquí si es success
}
```

### 2️⃣ Error

**Kotlin:**
```kotlin
result.error(
    "ERROR_CODE",           // Código de error
    "Mensaje legible",      // Mensaje para usuario
    "Detalles técnicos"     // Detalles (opcional)
)
```

**Dart:**
```dart
try {
    await platform.invokeMethod('showToast', {...});
} on PlatformException catch (e) {
    print(e.code);      // "ERROR_CODE"
    print(e.message);   // "Mensaje legible"
    print(e.details);   // "Detalles técnicos"
}
```

### 3️⃣ No Implementado

**Kotlin:**
```kotlin
else -> result.notImplemented()
```

**Dart:**
```dart
try {
    await platform.invokeMethod('metodoQueNoExiste', {});
} on MissingPluginException {
    print("Método no implementado en esta plataforma");
}
```

---

## Serialización de Tipos

### Tipos permitidos:

| Dart | Kotlin | JSON | Ejemplo |
|------|--------|------|---------|
| `null` | `null` | `null` | `null` |
| `bool` | `Boolean` | `true/false` | `true` |
| `int` | `Int` / `Long` | `123` | `42` |
| `double` | `Double` | `1.23` | `3.14` |
| `String` | `String` | `"text"` | `"Hola"` |
| `List` | `List<*>` | `[...]` | `[1, 2, 3]` |
| `Map` | `Map<*, *>` | `{...}` | `{"key": "val"}` |

### Tipos complejos:

**Dart:**
```dart
await platform.invokeMethod('crearProducto', {
  'id': 1,                           // int
  'nombre': 'Smartphone',            // String
  'precio': 299.99,                  // double
  'activo': true,                    // bool
  'tags': ['android', 'flutter'],    // List
  'detalles': {
    'marca': 'Google',
    'procesador': 'Snapdragon'
  }                                   // Map
});
```

**Kotlin:**
```kotlin
when (call.method) {
    "crearProducto" -> {
        val id: Int? = call.argument("id")
        val nombre: String? = call.argument("nombre")
        val precio: Double? = call.argument("precio")
        val activo: Boolean? = call.argument("activo")
        val tags: List<String>? = call.argument("tags")
        val detalles: Map<String, String>? = call.argument("detalles")
        
        // Usar los valores
    }
}
```

---

## Comunicación Bidireccional

### Scenario: Capturar foto

**Dart (Solicita foto):**
```dart
final foto = await platform.invokeMethod('capturarFoto');
print(foto);  // Ruta de la foto: "/storage/.../IMG_123.jpg"
```

**Kotlin (Ejecuta y responde):**
```kotlin
when (call.method) {
    "capturarFoto" -> {
        // Abre Intent Camera
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
        startActivityForResult(intent, REQUEST_CODE)
        
        // Cuando la cámara retorna:
        val rutaFoto = "/storage/emulated/0/DCIM/Camera/IMG_123.jpg"
        result.success(rutaFoto)  // ← Responde a Flutter
    }
}
```

---

## MethodChannel Múltiples

Si tu app necesita múltiples canales:

**Dart:**
```dart
class NativeServices {
    static const toastChannel = MethodChannel('native.toast');
    static const cameraChannel = MethodChannel('native.camera');
    static const gpsChannel = MethodChannel('native.gps');
    
    static Future<void> mostrarToast(String msg) async {
        await toastChannel.invokeMethod('show', {'msg': msg});
    }
    
    static Future<String> capturarFoto() async {
        return await cameraChannel.invokeMethod('capture');
    }
    
    static Future<Map> obtenerUbicacion() async {
        return await gpsChannel.invokeMethod('getLocation');
    }
}
```

**Kotlin:**
```kotlin
override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    
    // Canal 1: Toast
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "native.toast")
        .setMethodCallHandler { call, result ->
            when (call.method) {
                "show" -> {
                    val msg = call.argument<String>("msg")
                    Toast.makeText(this, msg, Toast.LENGTH_SHORT).show()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    
    // Canal 2: Camera
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "native.camera")
        .setMethodCallHandler { call, result ->
            when (call.method) {
                "capture" -> {
                    val foto = capturarFotoNativo()
                    result.success(foto)
                }
                else -> result.notImplemented()
            }
        }
    
    // Canal 3: GPS
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "native.gps")
        .setMethodCallHandler { call, result ->
            when (call.method) {
                "getLocation" -> {
                    val ubicacion = obtenerUbicacionNativa()
                    result.success(ubicacion)
                }
                else -> result.notImplemented()
            }
        }
}
```

---

## Debugging MethodChannel

### Ver lo que se envía

**Dart:**
```dart
static Future<void> mostrarToastNativo({
    required String mensaje,
    String duracion = 'short',
}) async {
    try {
        print('Dart → Kotlin: showToast($mensaje, $duracion)');
        
        await platform.invokeMethod('showToast', {
            'mensaje': mensaje,
            'duracion': duracion,
        });
        
        print('Dart ← Kotlin: éxito');
    } on PlatformException catch (e) {
        print('Dart ← Kotlin: error ${e.code}');
    }
}
```

**Kotlin:**
```kotlin
when (call.method) {
    "showToast" -> {
        Log.d("MethodChannel", "Kotlin recibió: showToast")
        
        val mensaje: String? = call.argument("mensaje")
        val duracion: String? = call.argument("duracion")
        
        Log.d("MethodChannel", "mensaje=$mensaje, duracion=$duracion")
        
        if (mensaje != null) {
            Toast.makeText(this, mensaje, Toast.LENGTH_SHORT).show()
            Log.d("MethodChannel", "Toast mostrado, respondiendo a Dart")
            result.success("Toast mostrado")
        }
    }
}
```

**Logcat:**
```
D/MethodChannel: Kotlin recibió: showToast
D/MethodChannel: mensaje=Producto creado, duracion=short
D/MethodChannel: Toast mostrado, respondiendo a Dart
```

---

## Errores Comunes

### ❌ Error 1: Nombre del canal no coincide

**Dart:**
```dart
static const platform = MethodChannel('native.toast');  // "native.toast"
```

**Kotlin:**
```kotlin
private val CHANNEL = "com.example.native"  // ❌ DIFERENTE
```

**Resultado:** `MissingPluginException: No implementation found`

**Solución:**
```kotlin
private val CHANNEL = "native.toast"  // ✅ Mismo nombre
```

---

### ❌ Error 2: Tipo incorrecto de argumento

**Dart:**
```dart
await platform.invokeMethod('suma', {
    'a': "123",     // ❌ String, pero esperaba Int
    'b': 456,
});
```

**Kotlin:**
```kotlin
val a: Int? = call.argument("a")  // Obtiene null
val b: Int? = call.argument("b")  // Obtiene 456
```

**Solución:**
```dart
await platform.invokeMethod('suma', {
    'a': 123,      // ✅ Int
    'b': 456,
});
```

---

### ❌ Error 3: No llamar a result

**Kotlin:**
```kotlin
when (call.method) {
    "showToast" -> {
        Toast.makeText(this, "Hola", Toast.LENGTH_SHORT).show()
        // ❌ FALTA: result.success(null)
    }
}
```

**Resultado:** Dart espera respuesta infinitamente (timeout)

**Solución:**
```kotlin
when (call.method) {
    "showToast" -> {
        Toast.makeText(this, "Hola", Toast.LENGTH_SHORT).show()
        result.success(null)  // ✅ Siempre responde
    }
}
```

---

### ❌ Error 4: Olvidar super.configureFlutterEngine()

**Kotlin:**
```kotlin
override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    // ❌ FALTA: super.configureFlutterEngine(flutterEngine)
    
    MethodChannel(...).setMethodCallHandler { ... }
}
```

**Resultado:** ChannelNotImplemented Exception

**Solución:**
```kotlin
override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)  // ✅ PRIMERO
    
    MethodChannel(...).setMethodCallHandler { ... }
}
```

---

## Ejemplo Completo: Sistema de Notificación

### Escenario:
El usuario crea un producto. La app debe:
1. Mostrar SnackBar de Flutter
2. Mostrar Toast nativo de Android
3. Guardar en base de datos nativa (Kotlin)
4. Responder a Flutter con el ID generado

### Dart:

```dart
// lib/services/notification_service.dart
import 'package:flutter/services.dart';

class NotificationService {
    static const platform = MethodChannel('com.taller3.notification');
    
    static Future<int> crearProductoConNotificacion({
        required String nombre,
        required String descripcion,
    }) async {
        try {
            final id = await platform.invokeMethod('crearProducto', {
                'nombre': nombre,
                'descripcion': descripcion,
            });
            
            return id as int;
        } on PlatformException catch (e) {
            print("Error: ${e.message}");
            rethrow;
        }
    }
}
```

### Kotlin:

```kotlin
// MainActivity.kt
override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    
    MethodChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        "com.taller3.notification"
    ).setMethodCallHandler { call, result ->
        when (call.method) {
            "crearProducto" -> {
                val nombre = call.argument<String>("nombre")
                val descripcion = call.argument<String>("descripcion")
                
                if (nombre != null && descripcion != null) {
                    // 1. Mostrar Toast nativo
                    Toast.makeText(
                        this,
                        "Creando $nombre...",
                        Toast.LENGTH_SHORT
                    ).show()
                    
                    // 2. Guardar en base de datos nativa (simulado)
                    val idGenerado = guardarEnBaseDatos(nombre, descripcion)
                    
                    // 3. Responder a Flutter
                    result.success(idGenerado)
                } else {
                    result.error("MISSING_PARAMS", "Faltan parámetros", null)
                }
            }
            else -> result.notImplemented()
        }
    }
}

private fun guardarEnBaseDatos(nombre: String, descripcion: String): Int {
    // Simulación
    return (System.currentTimeMillis() % 10000).toInt()
}
```

### Uso en Flutter:

```dart
// lib/screens/formulario_producto_screen.dart
Future<void> _guardarProducto(BuildContext context) async {
    try {
        // 1. Mostrar SnackBar de Flutter
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Creando producto...')),
        );
        
        // 2. Llamar a NotificationService (que usa MethodChannel)
        final id = await NotificationService.crearProductoConNotificacion(
            nombre: _nombreController.text,
            descripcion: _descripcionController.text,
        );
        
        // 3. Producto creado con ID = id
        print("Producto creado con ID: $id");
        
        // 4. Navegar atrás
        Navigator.pop(context);
        
    } on PlatformException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.message}')),
        );
    }
}
```

---

## Comparación: Flutter ↔ Nativo

| Tarea | Flutter (Dart) | Android Nativo (Kotlin) |
|------|------|------|
| **Toast** | `ScaffoldMessenger.showSnackBar()` | `Toast.makeText().show()` |
| **Diálogo** | `showDialog()` | `AlertDialog.Builder().show()` |
| **Imagen** | `Image.network()` | `ImageView + Glide/Picasso` |
| **API REST** | `http` o `dio` | `Retrofit` o `OkHttp` |
| **Base de datos** | `sqlite3` o `hive` | `Room` o `Realm` |

El MethodChannel **cierra la brecha** permitiendo que ambos mundos se comuniquen.

---

**Última actualización:** Mayo 2026
