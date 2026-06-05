import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final productService = ProductService();
  final List<Product> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await productService.getProducts();

    if (!mounted) return;
    setState(() {
      products
        ..clear()
        ..addAll(data);
      isLoading = false;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.dispose();
  }

  Future<void> addProduct() async {
    if (nameController.text.trim().isEmpty) return;

    final product = Product(
      productId: 0,
      productName: nameController.text.trim(),
      category: categoryController.text.trim(),
      price: double.tryParse(priceController.text) ?? 0,
      stockQuantity: int.tryParse(stockController.text) ?? 0,
    );

    await productService.addProduct(product);
    await loadProducts();

    nameController.clear();
    categoryController.clear();
    priceController.clear();
    stockController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Products',
      subtitle: 'Manage product records and stock quantity.',
      child: Column(
        children: [
          _FormPanel(
            children: [
              CustomTextField(
                label: 'Product Name',
                hint: 'Laptop',
                controller: nameController,
              ),
              CustomTextField(
                label: 'Category',
                hint: 'Electronics',
                controller: categoryController,
              ),
              CustomTextField(
                label: 'Price',
                hint: '125000',
                controller: priceController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'Stock',
                hint: '12',
                controller: stockController,
                keyboardType: TextInputType.number,
              ),
              CustomButton(
                text: 'Add Product',
                icon: Icons.add,
                onPressed: addProduct,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            )
          else
            _TablePanel(
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('ID')),
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Price')),
                  DataColumn(label: Text('Stock')),
                ],
                rows: products
                    .map(
                      (product) => DataRow(
                        cells: [
                          DataCell(Text(product.productId.toString())),
                          DataCell(Text(product.productName)),
                          DataCell(Text(product.category)),
                          DataCell(
                            Text('PKR ${product.price.toStringAsFixed(0)}'),
                          ),
                          DataCell(Text(product.stockQuantity.toString())),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _PageFrame({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280))),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

class _FormPanel extends StatelessWidget {
  final List<Widget> children;

  const _FormPanel({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _panelDecoration(),
      child: Wrap(spacing: 12, runSpacing: 12, children: children),
    );
  }
}

class _TablePanel extends StatelessWidget {
  final Widget child;

  const _TablePanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: _panelDecoration(),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: child,
      ),
    );
  }
}

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: const Color(0xFFE5E7EB)),
  );
}
