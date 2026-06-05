import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../models/employee_model.dart';
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../services/customer_service.dart';
import '../services/employee_service.dart';
import '../services/product_service.dart';
import '../services/sales_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productsFuture = ProductService().getProducts();
    final customersFuture = CustomerService().getCustomers();
    final employeesFuture = EmployeeService().getEmployees();
    final salesFuture = SalesService().getSales();

    return Padding(
      padding: const EdgeInsets.all(28),
      child: FutureBuilder(
        future: Future.wait([
          productsFuture,
          customersFuture,
          employeesFuture,
          salesFuture,
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data![0] as List<Product>;
          final customers = snapshot.data![1] as List<Customer>;
          final employees = snapshot.data![2] as List<Employee>;
          final sales = snapshot.data![3] as List<Sale>;
          final totalSales = sales.fold<double>(
            0,
            (sum, sale) => sum + sale.totalAmount,
          );

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Overview of products, customers, employees, and sales.',
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _StatCard(
                      title: 'Products',
                      value: products.length.toString(),
                      icon: Icons.inventory_2_outlined,
                      color: const Color(0xFF2563EB),
                    ),
                    _StatCard(
                      title: 'Customers',
                      value: customers.length.toString(),
                      icon: Icons.people_outline,
                      color: const Color(0xFF059669),
                    ),
                    _StatCard(
                      title: 'Employees',
                      value: employees.length.toString(),
                      icon: Icons.badge_outlined,
                      color: const Color(0xFF7C3AED),
                    ),
                    _StatCard(
                      title: 'Total Sales',
                      value: 'PKR ${totalSales.toStringAsFixed(0)}',
                      icon: Icons.payments_outlined,
                      color: const Color(0xFFDC2626),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: _panelDecoration(),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Project Architecture',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Flutter Web -> Node.js Express API -> MySQL Database',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF6B7280))),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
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
