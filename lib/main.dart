/// TALLER ACADÉMICO: FLUTTER Y ARQUITECTURA MÓVIL
/// ===============================================
/// 
/// OBJETIVO DEL TALLER:
/// Entender cómo Flutter renderiza interfaces sin usar componentes Android nativos,
/// y cómo se comunica con código nativo Android usando MethodChannel.
/// 
/// CONCEPTOS CLAVE A APRENDER:
/// ===========================
/// 
/// 1. FLUTTER NO UTILIZA COMPONENTES NATIVOS
/// ------------------------------------------
/// Cuando desarrollas en Flutter, NO usas:
/// - android.widget.Button
/// - android.widget.EditText
/// - android.widget.RecyclerView
/// - android.widget.ImageView
/// 
/// En su lugar, Flutter DIBUJA todo usando Skia (motor gráfico):
/// ┌────────────────────────────────────────────┐
/// │ Flutter Application (Dart)                 │
/// │ ┌──────────────────────────────────────┐   │
/// │ │ Widgets (Material 3)                 │   │
/// │ │ - Buttons, TextFields, Cards, etc.   │   │
/// │ └────────────────┬─────────────────────┘   │
/// │                  │                          │
/// │                  ▼                          │
/// │ ┌──────────────────────────────────────┐   │
/// │ │ Flutter Engine (C++)                 │   │
/// │ │ - Layout & Rendering                 │   │
/// │ └────────────────┬─────────────────────┘   │
/// │                  │                          │
/// │                  ▼                          │
/// │ ┌──────────────────────────────────────┐   │
/// │ │ Skia / Impeller Graphics Engine      │   │
/// │ │ - Dibuja píxeles                     │   │
/// │ └────────────────┬─────────────────────┘   │
/// │                  │                          │
/// │                  ▼                          │
/// │ ┌──────────────────────────────────────┐   │
/// │ │ FlutterView (Android View)           │   │
/// │ │ - Un ÚNICO componente Android        │   │
/// │ │ - Todo se dibuja aquí                │   │
/// │ └──────────────────────────────────────┘   │
/// └────────────────────────────────────────────┘
/// 
/// 
/// 2. FLUTTERVIEW vs COMPONENTES NATIVOS
/// =====================================
/// 
/// ANDROID NATIVO:
/// ┌─────────────────────────────┐
/// │ Activity / Fragment         │
/// │ ├── LinearLayout             │
/// │ │   ├── Button               │
/// │ │   ├── EditText             │
/// │ │   ├── RecyclerView         │
/// │ │   └── ImageView            │
/// │ └── (Múltiples componentes)  │
/// └─────────────────────────────┘
/// 
/// FLUTTER:
/// ┌─────────────────────────────┐
/// │ FlutterView                 │
/// │ ├── Canvas (Skia)            │
/// │ │   ├── Botón (dibujado)     │
/// │ │   ├── Campo texto (dibujado)
/// │ │   ├── Lista (dibujada)     │
/// │ │   └── Imagen (dibujada)    │
/// │ └── (Todo dibujado)          │
/// └─────────────────────────────┘
/// 
/// 
/// 3. MÉTODO CHANNEL (Comunicación Flutter <-> Android)
/// ===================================================
/// 
/// Flutter es una capa que ejecuta código Dart en la máquina virtual
/// de Flutter, pero el dispositivo es Android (o iOS).
/// 
/// Para acceder a funciones nativas (como Toast, GPS, Cámara, etc.),
/// Flutter usa MethodChannel:
/// 
/// FLUJO:
/// 
///     Flutter (Dart)                      Android (Kotlin)
///     ──────────────                      ────────────────
///     
///     channel.invokeMethod()
///     ────────────────────→ MethodChannel ──→ Kotlin Handler
///                                              │
///                                              ▼
///                                              Toast.makeText()
///                                              .show()
///     
/// El mensaje se serializa a JSON y se envía a través del JNI
/// 
/// 
/// 4. MATERIAL 3
/// =============
/// Material 3 es el sistema de diseño más reciente de Google
/// que define colores, tipografía y componentes visuales.
/// 
/// Todos estos componentes en esta app son renderizados por Flutter,
/// NO por el sistema Android.
/// 
/// 
/// 5. INSPECCIÓN EN ANDROID STUDIO LAYOUT INSPECTOR
/// =================================================
/// 
/// Abre: Tools > Layout Inspector
/// 
/// Verás:
/// 
/// ├── DecorView
/// │   └── LinearLayout
/// │       ├── FlutterView  <── TODO AQUÍ
/// │       │   └── Canvas (Skia) <── Toda la UI se dibuja aquí
/// │       └── Toast <── Aparece aquí (componente Android)
/// 
/// Nota: Si en la app usaras componentes nativos, verías:
/// ├── Button
/// ├── EditText
/// ├── RecyclerView
/// ├── etc.
/// 
/// Pero con Flutter, solo verás FlutterView y sus componentes dibujados

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/producto_service.dart';
import 'screens/lista_productos_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    /// ChangeNotifierProvider es un mecanismo simple de estado sin librerías externas complejas
    /// Simplemente notifica a los widgets que escuchan cambios
    return ChangeNotifierProvider(
      create: (context) => ProductoService(),
      child: MaterialApp(
        title: 'Taller Flutter',
        debugShowCheckedModeBanner: false,
        /// Material 3 Theme
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          /// Tipografía Material 3
          typography: Typography.material2021(
            platform: TargetPlatform.android,
          ),
          /// Estilo de componentes Material 3
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
          ),
          /// Estilos de botones
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          /// Estilo de tarjetas
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const ListaProductosScreen(),
      ),
    );
  }
}
