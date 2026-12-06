import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../domain/api_exception.dart';
import '../../domain/entities/product.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/catalog_view_model.dart';

/// Un mismo formulario para crear (product == null) y para editar.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.product?.title);
  late final _brand = TextEditingController(text: widget.product?.brand);
  late final _price = TextEditingController(
    text: widget.product?.price.toStringAsFixed(2),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  late final _imageUrl = TextEditingController(text: widget.product?.imageUrl);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late String _category = widget.product?.category ?? 'components';
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in [
      _title,
      _brand,
      _price,
      _stock,
      _imageUrl,
      _description,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Campo obligatorio' : null;

  double? _parsePrice(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final base = widget.product;
    final product = Product(
      id: base?.id,
      apiId: base?.apiId,
      rating: base?.rating ?? 0,
      title: _title.text.trim(),
      brand: _brand.text.trim(),
      category: _category,
      price: _parsePrice(_price.text)!,
      stock: int.parse(_stock.text),
      imageUrl: _imageUrl.text.trim(),
      description: _description.text.trim(),
    );

    final catalog = context.read<CatalogViewModel>();
    final cart = context.read<CartViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await catalog.save(product);
      await cart.load();
      navigator.pop(product);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              base == null ? 'Producto registrado' : 'Cambios guardados',
            ),
          ),
        );
    } catch (e) {
      debugPrint('$e');
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException ? e.message : 'No se pudo guardar el producto',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.product == null;
    const gap = SizedBox(height: 14);

    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'NUEVO PRODUCTO' : 'EDITAR')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                validator: _required,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              gap,
              TextFormField(
                controller: _brand,
                validator: _required,
                decoration: const InputDecoration(labelText: 'Marca'),
              ),
              gap,
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: [
                  for (final entry in categoryLabels.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (value) => _category = value!,
              ),
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Precio (US\$)',
                      ),
                      validator: (value) {
                        final price = _parsePrice(value ?? '');
                        return price == null || !price.isFinite || price <= 0
                            ? 'Precio inválido'
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stock,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: const InputDecoration(labelText: 'Stock'),
                      validator: _required,
                    ),
                  ),
                ],
              ),
              gap,
              TextFormField(
                controller: _imageUrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL de imagen (opcional)',
                ),
                validator: (value) {
                  final url = (value ?? '').trim();
                  if (url.isEmpty) return null;
                  return url.startsWith('https://')
                      ? null
                      : 'Debe empezar con https://';
                },
              ),
              gap,
              TextFormField(
                controller: _description,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(isNew ? 'REGISTRAR' : 'GUARDAR CAMBIOS'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
