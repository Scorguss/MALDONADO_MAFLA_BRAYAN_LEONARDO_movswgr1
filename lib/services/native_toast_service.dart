/// Servicio de Native Toast usando MethodChannel
/// 
/// EXPLICACIÓN EDUCATIVA:
/// =====================
/// 
/// ¿QUÉ ES UN METHODCHANNEL?
/// --------------------------
/// MethodChannel es un mecanismo de comunicación bidireccional entre Flutter y código nativo (Android/iOS).
/// 
/// ARQUITECTURA:
/// Flutter (Dart) <---MethodChannel---> Android (Kotlin)
/// 
/// Flutter envía mensajes a Android a través del canal "native.toast"
/// Android ejecuta el código nativo y puede devolver respuestas a Flutter
/// 
/// 
/// ¿POR QUÉ FLUTTER NO USA TOASTS NATIVOS?
/// -----------------------------------------
/// Flutter renderiza su propia interfaz usando Skia (ahora Impeller):
/// 
/// ┌─────────────────────────────────────────────┐
/// │  Flutter App                                │
/// │  ┌───────────────────────────────────────┐  │
/// │  │ Widgets Flutter (Dart)                │  │
/// │  │ - Material 3 Components               │  │
/// │  │ - SnackBar, Dialogs, Botones, etc.   │  │
/// │  └─────────────┬───────────────────────┘  │
/// │                │                           │
/// │  ┌─────────────▼───────────────────────┐  │
/// │  │ Flutter Engine (C++)                 │  │
/// │  │ - Renderiza widgets                 │  │
/// │  │ - Maneja input/eventos              │  │
/// │  └─────────────┬───────────────────────┘  │
/// │                │                           │
/// │  ┌─────────────▼───────────────────────┐  │
/// │  │ Skia / Impeller (Graphics Engine)  │  │
/// │  │ - Dibuja pieles, botones, texto    │  │
/// │  │ - NO usa componentes nativos       │  │
/// │  └─────────────┬───────────────────────┘  │
/// │                │                           │
/// │  ┌─────────────▼───────────────────────┐  │
/// │  │ FlutterView (Android)               │  │
/// │  │ - Único componente Android          │  │
/// │  │ - Todo se dibuja aquí               │  │
/// │  └───────────────────────────────────┘  │
/// │                                           │
/// │  ╔═══════════════════════════════════╗  │
/// │  ║ SnackBar es FLUTTER, no Android   ║  │
/// │  ║ Se renderiza sobre FlutterView    ║  │
/// │  ╚═══════════════════════════════════╝  │
/// └─────────────────────────────────────────────┘
/// 
/// 
/// ¿QUÉ ES UN TOAST NATIVO ANDROID?
/// ----------------------------------
/// Toast es un componente Android que aparece en la capa del sistema:
/// 
/// ┌────────────────────────────────────┐
/// │ Android Toast (Nativo)             │
/// │ ┌──────────────────────────────┐   │
/// │ │ "Eliminado correctamente"    │   │
/// │ └──────────────────────────────┘   │
/// │ Flotante sobre la app               │
/// └────────────────────────────────────┘
/// 
/// Para acceder a Toast desde Flutter, usamos MethodChannel
/// que invoca código Kotlin nativo: Toast.makeText(...)
/// 
/// 
/// FLUJO DE COMUNICACIÓN:
/// =====================
/// 
/// 1. Usuario ejecuta acción en Flutter (ej: eliminar)
/// 2. Flutter llama: channel.invokeMethod('showNativeToast', {'mensaje': '...'})
/// 3. MethodChannel serializa el mensaje
/// 4. Android recibe el mensaje en MainChannel
/// 5. Android ejecuta: Toast.makeText(context, mensaje, LENGTH_SHORT).show()
/// 6. Toast aparece en la pantalla (fuera del FlutterView)
/// 
/// 
/// INSPECCIÓN EN ANDROID STUDIO LAYOUT INSPECTOR:
/// ===============================================
/// 
/// Abriendo Layout Inspector verás:
/// 
/// ├── FrameLayout (Window)
/// │   ├── FlutterView  <-- TODO dibujado por Flutter está aquí
/// │   │   ├── Canvas (Skia/Impeller)
/// │   │   ├── Material 3 Buttons
/// │   │   ├── SnackBar
/// │   │   ├── Cards
/// │   │   └── Toda la UI
/// │   └── Toast (Aparece aquí cuando se invoca vía MethodChannel)
///
/// El Toast NOT está en FlutterView, está en la capa del sistema Android
library;

import 'package:flutter/services.dart';

class NativeToastService {
  /// Nombre del canal de comunicación
  /// Debe coincidir con el nombre definido en Kotlin
  static const platform = MethodChannel('native.toast');

  /// Muestra un Toast nativo de Android
  /// 
  /// Este método demuestra la comunicación Flutter <-> Android
  /// mediante MethodChannel
  /// 
  /// [mensaje]: El texto a mostrar en el Toast
  /// [duracion]: 'short' para 2 segundos, 'long' para 3.5 segundos
  static Future<void> mostrarToastNativo({
    required String mensaje,
    String duracion = 'short',
  }) async {
    try {
      // Invocamos el método 'showToast' en Android (Kotlin)
      // Pasamos argumentos como un Map
      await platform.invokeMethod('showToast', {
        'mensaje': mensaje,
        'duracion': duracion,
      });
    } on PlatformException catch (e) {
      // Si hay error en la comunicación, lo capturamos
      print("Error al mostrar Toast nativo: ${e.message}");
    }
  }

  /// Método alternativo para mostrar Toast corto
  static Future<void> mostrarToastCorto(String mensaje) async {
    await mostrarToastNativo(mensaje: mensaje, duracion: 'short');
  }

  /// Método alternativo para mostrar Toast largo
  static Future<void> mostrarToastLargo(String mensaje) async {
    await mostrarToastNativo(mensaje: mensaje, duracion: 'long');
  }
}
