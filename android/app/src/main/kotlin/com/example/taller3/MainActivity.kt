package com.example.taller3

import android.os.Build
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// TALLER ACADÉMICO: MethodChannel en Android
/// ============================================
/// 
/// ¿QUÉ PASA AQUÍ?
/// ===============
/// 
/// Este archivo implementa la parte Android del MethodChannel.
/// Recibe llamadas desde Flutter (Dart) y ejecuta código nativo.
/// 
/// ARQUITECTURA:
/// 
/// 1. Flutter lado (Dart):
///    channel.invokeMethod('showToast', {'mensaje': 'Hola'})
/// 
/// 2. Viaja a través de MethodChannel (serialización JSON)
/// 
/// 3. Android lado (Kotlin - Este archivo):
///    setMethodCallHandler() recibe la llamada
///    Ejecuta: Toast.makeText(...).show()
/// 
/// 4. El Toast aparece en la pantalla (componente Android nativo)
///    flotando SOBRE el FlutterView
/// 
/// 
/// ¿POR QUÉ USAR METHODCHANNEL?
/// ============================
/// 
/// Flutter renderiza su propio UI con Skia, pero necesita acceder a:
/// - Cámara (API Android)
/// - GPS/Location (API Android)
/// - Bluetooth (API Android)
/// - Toast (API Android)  <-- Eso es lo que hacemos aquí
/// - Sistema de permisos (API Android)
/// 
/// MethodChannel es el puente entre Dart y Kotlin.
/// 
/// 
/// FLUJO TÉCNICO COMPLETO:
/// =======================
/// 
/// ┌─────────────────────────────────────────────────────────────┐
/// │ Flutter App (Dart)                                          │
/// │ ┌───────────────────────────────────────────────────────┐   │
/// │ │ NativeToastService.mostrarToastNativo(                │   │
/// │ │   mensaje: 'Producto creado'                          │   │
/// │ │ )                                                      │   │
/// │ └──────────────────┬──────────────────────────────────┘   │
/// │                    │                                        │
/// │                    ▼                                        │
/// │         invokeMethod() en Dart                             │
/// │         Mensaje: {'method': 'showToast',                  │
/// │                   'args': {'mensaje': '...', 'duration': '...'}}
/// │                    │                                        │
/// └────────────────────┼────────────────────────────────────────┘
///                      │ (Serializa a JSON)
///                      │ (Envía vía JNI)
/// ┌────────────────────▼────────────────────────────────────────┐
/// │ Android (Kotlin) - MainActivity.kt                          │
/// │ ┌───────────────────────────────────────────────────────┐   │
/// │ │ setMethodCallHandler { call, result ->               │   │
/// │ │   when (call.method) {                              │   │
/// │ │     "showToast" -> {                                │   │
/// │ │       val mensaje = call.argument<String>("mensaje") │   │
/// │ │       val duracion = call.argument<String>("duracion")
/// │ │       Toast.makeText(                               │   │
/// │ │         context,                                    │   │
/// │ │         mensaje,                                    │   │
/// │ │         duracion == "long" ? LENGTH_LONG : LENGTH_SHORT
/// │ │       ).show()                                      │   │
/// │ │     }                                                │   │
/// │ │   }                                                  │   │
/// │ │ }                                                    │   │
/// │ └────────────────────┬────────────────────────────────┘   │
/// │                      │                                      │
/// │                      ▼                                      │
/// │            Toast aparece en pantalla                       │
/// │            (componente Android nativo)                     │
/// └───────────────────────────────────────────────────────────┘
/// 
/// 
/// DIFERENCIA ENTRE SNACKBAR Y TOAST:
/// ===================================
/// 
/// SNACKBAR (Flutter):
/// - Se renderiza por Flutter (Skia)
/// - Aparece dentro de FlutterView
/// - Tiene acceso a Dart/Flutter
/// - Se controla desde el código Flutter
/// 
/// TOAST (Android nativo):
/// - Componente Android real
/// - Aparece FUERA de FlutterView
/// - En la capa del sistema Android
/// - No se puede controlar desde Dart
/// 
/// Este taller muestra AMBOS para que entiendas la diferencia.

class MainActivity : FlutterActivity() {
    /// Nombre del canal de comunicación
    /// Debe coincidir con el nombre en Flutter
    private val CHANNEL = "native.toast"

    /// Este método se ejecuta cuando el motor Flutter está listo
    /// Aquí configuramos el MethodChannel
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        /// Obtiene el canal de acceso a métodos
        /// dartExecutor.binaryMessenger es el comunicador entre Dart y Kotlin
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                // call.method: nombre del método a ejecutar
                // call.arguments: argumentos enviados desde Flutter

                when (call.method) {
                    "showToast" -> {
                        // Recibe los argumentos del método
                        val mensaje: String? = call.argument("mensaje")
                        val duracion: String? = call.argument("duracion")

                        // Validar que los argumentos no sean null
                        if (mensaje != null) {
                            // Determinar la duración del Toast
                            val duracionMs = if (duracion == "long") {
                                Toast.LENGTH_LONG
                            } else {
                                Toast.LENGTH_SHORT
                            }

                            // AQUÍ ES DONDE SE EJECUTA EL CÓDIGO NATIVO
                            // Toast es un componente real de Android
                            // No está renderizado por Flutter
                            // Aparece en la capa del sistema
                            Toast.makeText(
                                this,  // context
                                mensaje,  // text
                                duracionMs  // duration
                            ).show()

                            // Responde a Flutter que la operación fue exitosa
                            result.success("Toast mostrado")
                        } else {
                            // Si hay error, informar a Flutter
                            result.error(
                                "MISSING_PARAMS",
                                "Parámetro 'mensaje' es requerido",
                                null
                            )
                        }
                    }
                    else -> {
                        // Método no implementado
                        result.notImplemented()
                    }
                }
            }
    }
}
