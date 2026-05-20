# 🚀 Guía de Compilación y Verificación

## ✅ Requisitos Previos

### Sistema Operativo
- ✅ Windows 10/11, macOS, o Linux
- ✅ Admin access (para instalar herramientas)

### Software Requerido

1. **Flutter SDK**
   ```bash
   flutter --version
   ```
   Debería mostrar: `Flutter X.Y.Z`

2. **Dart SDK**
   ```bash
   dart --version
   ```
   Incluido con Flutter SDK

3. **Android SDK** (para compilar Android)
   ```bash
   flutter doctor
   ```

4. **Git** (opcional pero recomendado)
   ```bash
   git --version
   ```

### Validación de Setup

```bash
flutter doctor
```

Debería mostrar:
```
✓ Flutter (Channel stable, 3.x.x, on Windows 10)
✓ Android toolchain - develop for Android devices
✓ Chrome - develop for the web
✓ VS Code (version X.X.X)
✓ Android Studio (version X.X.X)
```

Si hay ✗, ejecuta:
```bash
flutter doctor --android-licenses
```

---

## 📥 Pasos para Compilar

### 1️⃣ Descargar el Proyecto

```bash
# Navegar a la carpeta del proyecto
cd c:\Users\Leo\Downloads\taller3

# O clonarlo si está en un repositorio
git clone <URL_REPOSITORIO>
cd taller3
```

### 2️⃣ Instalar Dependencias

```bash
# Descargar dependencias Dart/Flutter
flutter pub get

# O para actualizar a versiones más recientes
flutter pub upgrade
```

Debería mostrar:
```
Running "flutter pub get" in taller3...
Resolving dependencies...
Got dependencies!
```

### 3️⃣ Verificar la Estructura

```bash
# Listar archivos generados
flutter analyze

# Debería mostrar: "No issues found!" o solo warnings menores
```

### 4️⃣ Compilar APK (Debug)

```bash
# Generar APK de debug
flutter build apk --debug

# Ubicación: build/app/outputs/flutter-apk/app-debug.apk
```

O compilar APK Release (optimizado):

```bash
# Generar APK release (más pequeño, más rápido)
flutter build apk --release

# Ubicación: build/app/outputs/flutter-apk/app-release.apk
```

### 5️⃣ Conectar Dispositivo

**Opción A: Emulador Android**
```bash
# Listar emuladores disponibles
flutter emulators

# Lanzar un emulador
flutter emulators --launch <EMULATOR_NAME>
```

**Opción B: Dispositivo Físico**
1. Conectar vía USB
2. Activar "USB Debugging" en Configuración → Opciones de Desarrollador
3. Permitir conexión

Verificar conexión:
```bash
flutter devices

# Debería listar el dispositivo conectado
```

### 6️⃣ Ejecutar la App

```bash
# Ejecutar en modo debug (con hot reload)
flutter run

# Presionar 'r' en terminal para hot reload
# Presionar 'R' en terminal para hot restart
# Presionar 'q' para salir
```

O con verbose:

```bash
flutter run -v
```

Esperar mensaje:
```
✓ Built build/app/outputs/flutter-apk/app-debug.apk.
Installing and launching...
✓ Installed build/app/outputs/flutter-apk/app-debug.apk.
Launching lib/main.dart on <DEVICE_NAME>...
✓ Exited (sigterm)
```

---

## 🔍 Verificación de Funcionalidades

### ✅ 1. Pantalla de Listado

**Pasos:**
1. Ejecutar `flutter run`
2. Ver pantalla con título "Productos Flutter"
3. Verificar que aparecen 4 productos hardcoded

**Elementos esperados:**
- ✅ AppBar azul Material 3
- ✅ 4 Cards con imagen, título, descripción
- ✅ FloatingActionButton (FAB) rojo
- ✅ Scroll vertical funcional

### ✅ 2. Crear Producto

**Pasos:**
1. Tocar el FAB (botón rojo +)
2. Llenar los campos:
   - Nombre: "Test Product"
   - Descripción: "Descripción de prueba"
   - Imagen: "https://via.placeholder.com/400x300?text=Test"
   - Fecha: Seleccionar cualquier fecha
3. Tocar "Crear"

**Verificaciones:**
- ✅ SnackBar "Test Product creado" aparece
- ✅ Toast nativo "Producto creado" aparece (Android)
- ✅ Vuelve a pantalla de listado
- ✅ Nuevo producto aparece al inicio de la lista

### ✅ 3. Editar Producto

**Pasos:**
1. Tocar cualquier Card de producto
2. Cambiar el nombre a "Producto Editado"
3. Tocar "Actualizar"

**Verificaciones:**
- ✅ SnackBar "Producto Editado actualizado"
- ✅ Toast nativo "Producto actualizado"
- ✅ Nombre actualizado en el listado

### ✅ 4. Eliminar Producto

**Pasos:**
1. Long-press en una tarjeta (mantener presionado)
2. Aparece diálogo "¿Eliminar producto?"
3. Tocar botón rojo "Eliminar"

**Verificaciones:**
- ✅ Diálogo desaparece
- ✅ SnackBar "Nombre del producto eliminado"
- ✅ Producto desaparece del listado

### ✅ 5. Switch de Estado

**Pasos:**
1. Tocar cualquier producto para editar
2. Scroll abajo hasta ver Switch
3. Cambiar entre "Activo" e "Inactivo"
4. Tocar "Actualizar"

**Verificaciones:**
- ✅ Switch actualiza visualmente
- ✅ Chip en tarjeta cambias de "Activo" a "Inactivo"
- ✅ Color cambias (verde → gris)

### ✅ 6. DatePicker

**Pasos:**
1. Tocar cualquier producto
2. Tocar campo "Fecha del Producto"
3. Seleccionar una fecha del calendario
4. Tocar "OK"

**Verificaciones:**
- ✅ Dialog del calendario aparece
- ✅ Fecha seleccionada actualiza en formulario
- ✅ Al guardar, la fecha se persiste

### ✅ 7. Material 3 Design

**Verificaciones visuales:**
- ✅ Botones con esquinas redondeadas
- ✅ Cards con sombra suave (elevation)
- ✅ TextField con borde redondeado
- ✅ Colores coherentes (azul Material 3)
- ✅ Tipografía clara y legible

### ✅ 8. Toast Nativo (MethodChannel)

**Pasos:**
1. Crear un producto
2. Observar **DOS** notificaciones:
   - SnackBar gris inferior (Flutter)
   - Toast blanco flotante (Android nativo)

**Diferencias:**
- SnackBar: Dentro de la app, controlado por Flutter
- Toast: Fuera de la app, componente Android real

---

## 🔧 Troubleshooting

### ❌ Error: "flutter command not found"

**Solución:**
1. Instalar Flutter SDK desde https://flutter.dev/docs/get-started/install
2. Agregar Flutter a PATH:
   ```bash
   # Windows: C:\src\flutter\bin
   # Mac: ~/flutter/bin
   # Linux: ~/flutter/bin
   ```
3. Reiniciar terminal y verificar:
   ```bash
   flutter --version
   ```

---

### ❌ Error: "No connected devices"

**Solución:**
```bash
# Conectar emulador
flutter emulators --launch Pixel_4_API_30

# O conectar dispositivo físico
# 1. Conectar vía USB
# 2. Activar USB Debugging
# 3. Permitir en diálogo

# Listar dispositivos
flutter devices
```

---

### ❌ Error: "MissingPluginException: No implementation found"

**Causa:** El MethodChannel en Android no está configurado correctamente

**Solución:**
1. Verificar que `MainActivity.kt` tiene el handler
2. Verificar que el nombre del canal coincide: `"native.toast"`
3. Ejecutar:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

---

### ❌ Error: "Execution failed for task ':app:compileDebugKotlin'"

**Causa:** Error en compilación de Kotlin

**Solución:**
```bash
# Limpiar y recompilar
flutter clean
flutter pub get
flutter run -v  # Ver logs detallados
```

---

### ❌ Error: "GRADLE ERROR"

**Solución:**
```bash
# Limpiar gradle
cd android
./gradlew clean  # En Windows: gradlew clean

# Volver al proyecto
cd ..
flutter pub get
flutter run
```

---

### ❌ Cambios de código no se reflejan

**Solución:**

Usar Hot Restart en lugar de Hot Reload:
```bash
# Presionar 'R' en terminal (mayúscula)
# En lugar de 'r'
```

O limpiar y recompilar:
```bash
flutter clean
flutter run
```

---

### ❌ App se ejecuta pero no ve datos

**Verificaciones:**
1. ¿Se descargaron las dependencias?
   ```bash
   flutter pub get
   ```

2. ¿Están todos los archivos en lugar?
   ```bash
   lib/
   ├── models/
   │   ├── producto.dart
   │   └── producto_service.dart
   ├── screens/
   │   ├── lista_productos_screen.dart
   │   └── formulario_producto_screen.dart
   ├── widgets/
   │   └── producto_card.dart
   ├── services/
   │   └── native_toast_service.dart
   └── main.dart
   ```

3. ¿Es Provider versión correcta en pubspec.yaml?
   ```yaml
   dependencies:
     provider: ^6.1.0
   ```

---

## 🎬 Modo Release vs Debug

| Aspecto | Debug | Release |
|--------|-------|---------|
| **Velocidad compilación** | Rápida (2-3 min) | Lenta (5-10 min) |
| **Tamaño APK** | Grande (50-100 MB) | Pequeño (15-30 MB) |
| **Performance** | Lento | Rápido |
| **Hot Reload** | ✅ Sí | ❌ No |
| **Debugging** | ✅ Full debugging | ❌ Limitado |
| **Producción** | ❌ No | ✅ Sí |

**Para desarrollo:** `flutter run` (debug)
**Para producción:** `flutter build apk --release`

---

## 📊 Inspeccionar la App en Android Studio

### Layout Inspector

1. **Conectar dispositivo:**
   ```bash
   flutter run
   ```

2. **Abrir Android Studio**

3. **Tools → Layout Inspector**

4. **Seleccionar el proceso `com.example.taller3`**

5. **Verás:**
   ```
   ├── FlutterView
   │   └── [Todo dibujado por Skia]
   ```

### Logcat (Ver Logs)

1. **Android Studio → Logcat**

2. **Filtrar por:**
   ```
   flutter
   MethodChannel
   ```

3. **Ver logs de la app:**
   ```
   I/flutter: [logs de la app]
   D/MethodChannel: [logs del MethodChannel]
   ```

---

## 🐛 Debugging Avanzado

### DevTools (Herramientas de desarrollo)

```bash
# Iniciar DevTools
flutter pub global activate devtools
devtools

# O desde Flutter
flutter run
# En terminal: Abre devtools en el navegador

# O directamente
flutter pub global run devtools
```

### Usar DevTools

1. **Conectar app:**
   ```bash
   flutter run
   ```

2. **Copiar URL de DevTools** de la salida

3. **Abrir en navegador:** `http://localhost:9100`

4. **Panels útiles:**
   - **Inspector:** Ver widget tree
   - **Debugger:** Breakpoints, step through
   - **Console:** Logs
   - **Performance:** FPS, jank
   - **Memory:** Uso de RAM

### Breakpoints en Kotlin (MainActivity.kt)

1. Abrir Android Studio
2. Navegar a `android/app/src/main/kotlin/com/example/taller3/MainActivity.kt`
3. Hacer clic a la izquierda del número de línea para agregar breakpoint
4. Ejecutar app
5. Cuando se ejecute MethodChannel, se pausará en el breakpoint

---

## ✨ Características para Demostrar en Clase

### 1️⃣ Hot Reload (Flutter > Android Nativo)

```bash
# Terminal 1
flutter run

# Terminal 2 (mientras app está corriendo)
# Editar lib/main.dart, línea ~100
# Cambiar Colors.blue a Colors.red

# Presionar 'r' en Terminal 1
# La app actualiza en <1 segundo
```

### 2️⃣ Layout Inspector (FlutterView único)

Mostrar cómo **solo hay UN FlutterView**, no múltiples componentes.

### 3️⃣ SnackBar vs Toast

Crear producto y mostrar:
- SnackBar gris (Flutter, dentro)
- Toast blanco (Android, fuera)

### 4️⃣ Performance DevTools

Abrir DevTools → Performance
- Mostrar FPS
- Mostrar que no hay jank (frames > 16ms)
- Explicar por qué Flutter es rápido

---

## 📝 Checklist Final

- [ ] Descargar dependencias (`flutter pub get`)
- [ ] Verificar estructura de archivos
- [ ] Ejecutar `flutter analyze` (sin errores)
- [ ] Conectar emulador o dispositivo
- [ ] Ejecutar `flutter run`
- [ ] Verificar pantalla inicial aparece
- [ ] Crear producto (SnackBar + Toast)
- [ ] Editar producto
- [ ] Eliminar producto
- [ ] Cambiar estado (Switch)
- [ ] Seleccionar fecha (DatePicker)
- [ ] Abrir Layout Inspector (ver FlutterView)
- [ ] Abrir DevTools
- [ ] Demostrar Hot Reload

---

## 📞 Soporte

Si encuentras errores:

1. **Leer mensaje de error completamente**
2. **Buscar en Google:** `flutter error message`
3. **Stack Overflow:** Preguntar con el error específico
4. **Flutter Issues:** https://github.com/flutter/flutter/issues
5. **Ejecutar:**
   ```bash
   flutter doctor -v
   ```
   Compartir la salida

---

**Última actualización:** Mayo 2026

Taller Académico - Escuela Politécnica Nacional
