import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final customerService = CustomerService();
  final List<Customer> customers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    final data = await customerService.getCustomers();

    if (!mounted) return;
    setState(() {
      customers
        ..clear()
        ..addAll(data);
      isLoading = false;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> addCustomer() async {
    if (nameController.text.trim().isEmpty) return;

    final customer = Customer(
      customerId: 0,
      fullName: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
    );

    await customerService.addCustomer(customer);
    await loadCustomers();

    nameController.clear();
    emailController.clear();
    phoneController.clear();
    addressController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Customers',
      subtitle: 'Store customer contact and address details.',
      child: Column(
        children: [
          _FormPanel(
            children: [
              CustomTextField(
                label: 'Full Name',
                hint: 'Ali Khan',
                controller: nameController,
              ),
              CustomTextField(
                label: 'Email',
                hint: 'ali@example.com',
                controller: emailController,
              ),
              CustomTextField(
                label: 'Phone',
                hint: '0300-0000000',
                controller: phoneController,
              ),
              CustomTextField(
                label: 'Address',
                hint: 'Lahore',
                controller: addressController,
              ),
              CustomButton(
                text: 'Add Customer',
                icon: Icons.add,
                onPressed: addCustomer,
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
                  DataColumn(label: Text('Email')),
                  DataColumn(label: Text('Phone')),
                  DataColumn(label: Text('Address')),
                ],
                rows: customers
                    .map(
                      (customer) => DataRow(
                        cells: [
                          DataCell(Text(customer.customerId.toString())),
                          DataCell(Text(customer.fullName)),
                          DataCell(Text(customer.email)),
                          DataCell(Text(customer.phone)),
                          DataCell(Text(customer.address)),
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
