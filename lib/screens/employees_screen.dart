import 'package:flutter/material.dart';

import '../models/employee_model.dart';
import '../services/employee_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final titleController = TextEditingController();
  final salaryController = TextEditingController();
  final hireDateController = TextEditingController();
  final employeeService = EmployeeService();
  final List<Employee> employees = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    final data = await employeeService.getEmployees();

    if (!mounted) return;
    setState(() {
      employees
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
    titleController.dispose();
    salaryController.dispose();
    hireDateController.dispose();
    super.dispose();
  }

  Future<void> addEmployee() async {
    if (nameController.text.trim().isEmpty) return;

    final employee = Employee(
      employeeId: 0,
      fullName: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      jobTitle: titleController.text.trim(),
      salary: double.tryParse(salaryController.text) ?? 0,
      hireDate: hireDateController.text.trim(),
    );

    await employeeService.addEmployee(employee);
    await loadEmployees();

    nameController.clear();
    emailController.clear();
    phoneController.clear();
    titleController.clear();
    salaryController.clear();
    hireDateController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Employees',
      subtitle: 'Manage staff, job titles, salaries, and hire dates.',
      child: Column(
        children: [
          _FormPanel(
            children: [
              CustomTextField(
                label: 'Full Name',
                hint: 'Bilal Hassan',
                controller: nameController,
              ),
              CustomTextField(
                label: 'Email',
                hint: 'bilal@example.com',
                controller: emailController,
              ),
              CustomTextField(
                label: 'Phone',
                hint: '0311-0000000',
                controller: phoneController,
              ),
              CustomTextField(
                label: 'Job Title',
                hint: 'Manager',
                controller: titleController,
              ),
              CustomTextField(
                label: 'Salary',
                hint: '85000',
                controller: salaryController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'Hire Date',
                hint: '2026-06-05',
                controller: hireDateController,
              ),
              CustomButton(
                text: 'Add Employee',
                icon: Icons.add,
                onPressed: addEmployee,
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
                  DataColumn(label: Text('Job Title')),
                  DataColumn(label: Text('Salary')),
                  DataColumn(label: Text('Hire Date')),
                ],
                rows: employees
                    .map(
                      (employee) => DataRow(
                        cells: [
                          DataCell(Text(employee.employeeId.toString())),
                          DataCell(Text(employee.fullName)),
                          DataCell(Text(employee.email)),
                          DataCell(Text(employee.phone)),
                          DataCell(Text(employee.jobTitle)),
                          DataCell(
                            Text('PKR ${employee.salary.toStringAsFixed(0)}'),
                          ),
                          DataCell(Text(employee.hireDate)),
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
