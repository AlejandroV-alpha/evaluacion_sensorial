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
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Plato')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Ingrese un nombre' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Ingrese una descripción' : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.image),
                label: Text(_pickedFile != null ? 'Cambiar Imagen' : 'Seleccionar Imagen'),
                onPressed: _pickImage,
              ),
              if (_pickedFile != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: kIsWeb
                      ? Image.memory(_pickedFileBytes!, height: 150)
                      : Image.file(File(_pickedFile!.path!), height: 150),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _registrarPlato,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Registrar'),
              ),
            ],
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

    setState(() => _isLoading = true);
    final platoVM = context.read<PlatoViewModel>();

    try {
      final imageUrl = _pickedFile != null
          ? await ImageUploader.uploadImage(_pickedFile!, _pickedFileBytes)
          : null;

      await platoVM.createPlato(
        nombre: _nombreController.text,
        descripcion: _descripcionController.text,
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