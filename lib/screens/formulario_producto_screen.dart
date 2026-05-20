/// Pantalla de Formulario de Producto
/// 
/// COMPONENTES FLUTTER UTILIZADOS:
/// ================================
/// - TextField: NO es un EditText de Android, es renderizado por Flutter
/// - Switch: NO es un ToggleButton de Android, es renderizado por Flutter
/// - DatePicker: Dialog de Flutter, no componente nativo
/// - Button: Material 3 Button, renderizado por Flutter
/// 
/// Todos estos componentes se dibujan en el FlutterView usando Skia,
/// no son vistas nativas de Android

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../models/producto_service.dart';
import '../services/native_toast_service.dart';

class FormularioProductoScreen extends StatefulWidget {
  final Producto? producto; // null si es crear, Producto si es editar

  const FormularioProductoScreen({
    Key? key,
    this.producto,
  }) : super(key: key);

  @override
  State<FormularioProductoScreen> createState() => _FormularioProductoScreenState();
}

class _FormularioProductoScreenState extends State<FormularioProductoScreen> {
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _imagenController;
  late bool _activo;
  late DateTime _fechaSeleccionada;

  @override
  void initState() {
    super.initState();

    // Si es edición, cargar los datos del producto
    if (widget.producto != null) {
      _nombreController = TextEditingController(text: widget.producto!.nombre);
      _descripcionController = TextEditingController(text: widget.producto!.descripcion);
      _imagenController = TextEditingController(text: widget.producto!.imagen);
      _activo = widget.producto!.activo;
      _fechaSeleccionada = widget.producto!.fecha;
    } else {
      // Si es creación, inicializar campos vacíos
      _nombreController = TextEditingController();
      _descripcionController = TextEditingController();
      _imagenController = TextEditingController();
      _activo = true;
      _fechaSeleccionada = DateTime.now();
    }
  }

  @override
  void dispose() {
    // Liberar recursos de los controladores
    _nombreController.dispose();
    _descripcionController.dispose();
    _imagenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.producto != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Producto' : 'Crear Producto'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campo: Nombre
            _buildTextField(
              controller: _nombreController,
              label: 'Nombre del Producto',
              icon: Icons.shopping_bag,
              hint: 'Ej: Smartphone Flutter',
            ),
            const SizedBox(height: 16),

            // Campo: Descripción
            _buildTextField(
              controller: _descripcionController,
              label: 'Descripción',
              icon: Icons.description,
              hint: 'Describe el producto...',
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Campo: URL de Imagen
            _buildTextField(
              controller: _imagenController,
              label: 'URL de Imagen',
              icon: Icons.image,
              hint: 'https://ejemplo.com/imagen.jpg',
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 24),

            // Selector de Fecha
            _buildSelectorFecha(),
            const SizedBox(height: 24),

            // Switch de Estado (Activo/Inactivo)
            _buildSwitch(),
            const SizedBox(height: 32),

            // Botones de acción
            _buildBotonesAccion(context, esEdicion),
          ],
        ),
      ),
    );
  }

  /// Construye un TextField con Material 3
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Construye el selector de fecha con Material 3
  Widget _buildSelectorFecha() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fecha del Producto',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey[300]!),
          ),
          leading: const Icon(Icons.calendar_today),
          title: Text(_formatearFecha(_fechaSeleccionada)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: _mostrarSelectorFecha,
        ),
      ],
    );
  }

  /// Construye el Switch de Activo/Inactivo
  Widget _buildSwitch() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          _activo ? Icons.check_circle : Icons.cancel,
          color: _activo ? Colors.green : Colors.red,
        ),
        title: const Text('Estado del Producto'),
        subtitle: Text(_activo ? 'Activo' : 'Inactivo'),
        trailing: Switch(
          value: _activo,
          onChanged: (valor) {
            setState(() {
              _activo = valor;
            });
          },
        ),
      ),
    );
  }

  /// Construye los botones de acción (Guardar/Cancelar)
  Widget _buildBotonesAccion(BuildContext context, bool esEdicion) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            label: const Text('Cancelar'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _guardarProducto(context, esEdicion),
            icon: const Icon(Icons.save),
            label: Text(esEdicion ? 'Actualizar' : 'Crear'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Abre el selector de fecha de Flutter
  /// Este es showDatePicker de Flutter, renderizado por Flutter, NO por Android
  Future<void> _mostrarSelectorFecha() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _fechaSeleccionada = pickedDate;
      });
    }
  }

  /// Valida y guarda el producto
  void _guardarProducto(BuildContext context, bool esEdicion) {
    // Validación básica
    if (_nombreController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre es requerido')),
      );
      return;
    }

    if (_descripcionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La descripción es requerida')),
      );
      return;
    }

    if (_imagenController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La URL de imagen es requerida')),
      );
      return;
    }

    final productoService = Provider.of<ProductoService>(context, listen: false);

    if (esEdicion) {
      // Actualizar producto existente
      productoService.actualizarProducto(
        id: widget.producto!.id,
        nombre: _nombreController.text,
        descripcion: _descripcionController.text,
        imagen: _imagenController.text,
        activo: _activo,
        fecha: _fechaSeleccionada,
      );

      // SnackBar de Flutter
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_nombreController.text} actualizado'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Toast nativo de Android (vía MethodChannel)
      NativeToastService.mostrarToastCorto('Producto actualizado');
    } else {
      // Crear nuevo producto
      productoService.crearProducto(
        nombre: _nombreController.text,
        descripcion: _descripcionController.text,
        imagen: _imagenController.text,
        activo: _activo,
        fecha: _fechaSeleccionada,
      );

      // SnackBar de Flutter
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_nombreController.text} creado'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Toast nativo de Android (vía MethodChannel)
      NativeToastService.mostrarToastCorto('Producto creado');
    }

    Navigator.pop(context);
  }

  /// Formatea la fecha a formato legible
  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }
}
