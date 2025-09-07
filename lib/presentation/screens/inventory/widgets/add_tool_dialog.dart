import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/inventory_provider.dart';
import '../../../../core/models/tool.dart';
import '../../../../core/models/category.dart';

class AddToolDialog extends StatefulWidget {
  const AddToolDialog({super.key});

  @override
  State<AddToolDialog> createState() => _AddToolDialogState();
}

class _AddToolDialogState extends State<AddToolDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _variantController = TextEditingController();
  final _sizeController = TextEditingController();
  final _materialController = TextEditingController();
  final _quantityController = TextEditingController();
  
  Category? _selectedCategory;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _variantController.dispose();
    _sizeController.dispose();
    _materialController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Herramienta'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Category dropdown
                Consumer<InventoryProvider>(
                  builder: (context, provider, _) {
                    return DropdownButtonFormField<Category>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Categoría *',
                        border: OutlineInputBorder(),
                      ),
                      items: provider.categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (category) {
                        setState(() => _selectedCategory = category);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Por favor seleccione una categoría';
                        }
                        return null;
                      },
                    );
                  },
                ),
                SizedBox(height: 16.h),

                // Name field
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingrese el nombre';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),

                // Variant field
                TextFormField(
                  controller: _variantController,
                  decoration: const InputDecoration(
                    labelText: 'Variante',
                    hintText: 'Ej: Phillips, Plano, etc.',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),

                // Size field
                TextFormField(
                  controller: _sizeController,
                  decoration: const InputDecoration(
                    labelText: 'Tamaño',
                    hintText: 'Ej: 12mm, Grande, etc.',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),

                // Material field
                TextFormField(
                  controller: _materialController,
                  decoration: const InputDecoration(
                    labelText: 'Material',
                    hintText: 'Ej: Acero, Hule, etc.',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),

                // Quantity field
                TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingrese la cantidad';
                    }
                    final quantity = int.tryParse(value);
                    if (quantity == null || quantity <= 0) {
                      return 'Por favor ingrese una cantidad válida';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveTool,
          child: _isLoading
              ? SizedBox(
                  height: 16.h,
                  width: 16.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }

  Future<void> _saveTool() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final quantity = int.parse(_quantityController.text);
    final tool = Tool(
      identifier: '', // Will be generated automatically
      name: _nameController.text.trim(),
      categoryId: _selectedCategory!.id!,
      variant: _variantController.text.trim().isEmpty ? null : _variantController.text.trim(),
      size: _sizeController.text.trim().isEmpty ? null : _sizeController.text.trim(),
      material: _materialController.text.trim().isEmpty ? null : _materialController.text.trim(),
      quantity: quantity,
      availableQuantity: quantity,
      createdAt: DateTime.now(),
    );

    final success = await context.read<InventoryProvider>().addTool(tool);

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
              ? 'Herramienta agregada correctamente'
              : 'Error al agregar la herramienta'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
