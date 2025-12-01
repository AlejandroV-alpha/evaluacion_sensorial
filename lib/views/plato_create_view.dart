import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/plato_viewmodel.dart';
import '../services/image_uploader.dart';
import 'package:file_picker/file_picker.dart';

class PlatoCreateView extends StatefulWidget {
  const PlatoCreateView({super.key});

  @override
  State<PlatoCreateView> createState() => _PlatoCreateViewState();
}

class _PlatoCreateViewState extends State<PlatoCreateView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();

  PlatformFile? _pickedFile;
  Uint8List? _pickedFileBytes;

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registrar Plato',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepOrange,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _nombreController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del plato',
                      prefixIcon: const Icon(Icons.restaurant_menu),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLength: 30, // límite de caracteres
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es obligatorio';
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                        return 'El nombre solo puede contener letras y espacios';
                      }
                      if (value.trim().length > 30) {
                        return 'El nombre no puede superar los 30 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descripcionController,
                    minLines: 5, // textarea estilo
                    maxLines: null, // permite crecer dinámicamente
                    maxLength: 1000, // límite de caracteres
                    decoration: InputDecoration(
                      labelText: 'Descripción',
                      alignLabelWithHint: true,
                      prefixIcon: const Icon(Icons.description),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'La descripción es obligatoria';
                      }
                      if (value.trim().length > 1000) {
                        return 'La descripción no puede superar los 1000 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.image, color: Colors.deepOrange),
                    label: Text(
                      _pickedFile != null
                          ? 'Cambiar Imagen'
                          : 'Seleccionar Imagen',
                      style: const TextStyle(color: Colors.deepOrange),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Colors.deepOrange,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 20,
                      ),
                    ),
                    onPressed: _pickImage,
                  ),
                  if (_pickedFile != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb
                            ? Image.memory(
                                _pickedFileBytes!,
                                height: isMobile ? 180 : 250,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(_pickedFile!.path!),
                                height: isMobile ? 180 : 250,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle, color: Colors.white),
                    label: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Registrar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading ? null : _registrarPlato,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final file = await ImageUploader.pickImage(forWeb: kIsWeb);
    if (file != null) {
      setState(() {
        _pickedFile = file;
        _pickedFileBytes = file.bytes;
      });
    }
  }

  Future<void> _registrarPlato() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe seleccionar una imagen para el plato'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final platoVM = context.read<PlatoViewModel>();

    try {
      final imageUrl = await ImageUploader.uploadImage(
        _pickedFile!,
        _pickedFileBytes,
      );

      await platoVM.createPlato(
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        imagenUrl: imageUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plato registrado correctamente'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al registrar el plato'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}
