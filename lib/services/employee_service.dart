import '../models/employee_model.dart';
import 'api_service.dart';

class EmployeeService {
  final ApiService api = ApiService();

  Future<List<Employee>> getEmployees() async {
    final data = await api.get('employees');
    return data.map((json) => Employee.fromJson(json)).toList();
  }

  Future<void> addEmployee(Employee employee) async {
    await api.post('employees', employee.toJson());
  }
}
