import 'package:flutter/material.dart';

import '../models/sale_model.dart';
import '../services/sales_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final customerController = TextEditingController();
  final employeeController = TextEditingController();
  final productController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();
  final salesService = SalesService();
  final List<Sale> sales = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSales();
  }

  Future<void> loadSales() async {
    final data = await salesService.getSales();

    if (!mounted) return;
    setState(() {
      sales
        ..clear()
        ..addAll(data);
      isLoading = false;
    });
  }

  @override
  void dispose() {
    customerController.dispose();
    employeeController.dispose();
    productController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> addSale() async {
    if (customerController.text.trim().isEmpty ||
        productController.text.trim().isEmpty) {
      return;
    }

    final customerId = int.tryParse(customerController.text) ?? 0;
    final employeeId = int.tryParse(employeeController.text) ?? 0;
    final productId = int.tryParse(productController.text) ?? 0;
    final quantity = int.tryParse(quantityController.text) ?? 1;
    final price = double.tryParse(priceController.text) ?? 0;

    await salesService.addSale(
      customerId: customerId,
      employeeId: employeeId,
      productId: productId,
      quantity: quantity,
      unitPrice: price,
    );
    await loadSales();

    customerController.clear();
    employeeController.clear();
    productController.clear();
    quantityController.clear();
    priceController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Sales',
      subtitle: 'Create sales and view sale item totals.',
      child: Column(
        children: [
          _FormPanel(
            children: [
              CustomTextField(
                label: 'Customer ID',
                hint: '1',
                controller: customerController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'Employee ID',
                hint: '1',
                controller: employeeController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'Product ID',
                hint: '1',
                controller: productController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'Quantity',
                hint: '1',
                controller: quantityController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'Unit Price',
                hint: '125000',
                controller: priceController,
                keyboardType: TextInputType.number,
              ),
              CustomButton(
                text: 'Add Sale',
                icon: Icons.add,
                onPressed: addSale,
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
                  DataColumn(label: Text('Sale ID')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Employee')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Items')),
                  DataColumn(label: Text('Total')),
                ],
                rows: sales
                    .map(
                      (sale) => DataRow(
                        cells: [
                          DataCell(Text(sale.saleId.toString())),
                          DataCell(Text(sale.customerName)),
                          DataCell(Text(sale.employeeName)),
                          DataCell(Text(sale.saleDate)),
                          DataCell(
                            Text(
                              sale.items.map((i) => i.productName).join(', '),
                            ),
                          ),
                          DataCell(
                            Text('PKR ${sale.totalAmount.toStringAsFixed(0)}'),
                          ),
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
