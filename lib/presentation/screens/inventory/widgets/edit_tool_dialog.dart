import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/inventory_provider.dart';
import '../../../../core/models/tool.dart';
import '../../../../core/models/category.dart';

class EditToolDialog extends StatefulWidget {
  final Tool tool;

  const EditToolDialog({super.key, required this.tool});

  @override
  State<EditToolDialog> createState() => _EditToolDialogState();
}

class _EditToolDialogState extends State<EditToolDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _variantController;
  late final TextEditingController _sizeController;
  late final TextEditingController _materialController;
  late final TextEditingController _quantityController;
  
  Category? _selectedCategory;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tool.name);
    _variantController = TextEditingController(text: widget.tool.variant ?? '');
    _sizeController = TextEditingController(text: widget.tool.size ?? '');
    _materialController = TextEditingController(text: widget.tool.material ?? '');
    _quantityController = TextEditingController(text: widget.tool.quantity.toString());
    
    // Find the selected category
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<InventoryProvider>();
      _selectedCategory = provider.categories.firstWhere(
        (c) => c.id == widget.tool.categoryId,
      );
      setState(() {});
    });
  }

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
      title: Text('Editar ${widget.tool.name}'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Identifier (read-only)
                TextFormField(
                  initialValue: widget.tool.identifier,
                  decoration: const InputDecoration(
                    labelText: 'Identificador',
                    border: OutlineInputBorder(),
                  ),
                  enabled: false,
                ),
                SizedBox(height: 16.h),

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
                  decoration: InputDecoration(
                    labelText: 'Cantidad Total *',
                    helperText: 'Disponibles: ${widget.tool.availableQuantity}',
                    border: const OutlineInputBorder(),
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
                    final borrowed = widget.tool.quantity - widget.tool.availableQuantity;
                    if (quantity < borrowed) {
                      return 'No puede ser menor a $borrowed (cantidad prestada)';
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
          onPressed: _isLoading ? null : _updateTool,
          child: _isLoading
              ? SizedBox(
                  height: 16.h,
                  width: 16.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Actualizar'),
        ),
      ],
    );
  }

  Future<void> _updateTool() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final newQuantity = int.parse(_quantityController.text);
    final borrowed = widget.tool.quantity - widget.tool.availableQuantity;
    final newAvailableQuantity = newQuantity - borrowed;

    final updatedTool = widget.tool.copyWith(
      name: _nameController.text.trim(),
      categoryId: _selectedCategory!.id!,
      variant: _variantController.text.trim().isEmpty ? null : _variantController.text.trim(),
      size: _sizeController.text.trim().isEmpty ? null : _sizeController.text.trim(),
      material: _materialController.text.trim().isEmpty ? null : _materialController.text.trim(),
      quantity: newQuantity,
      availableQuantity: newAvailableQuantity,
    );

    final success = await context.read<InventoryProvider>().updateTool(updatedTool);

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
              ? 'Herramienta actualizada correctamente'
              : 'Error al actualizar la herramienta'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
