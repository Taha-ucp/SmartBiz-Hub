import '../models/customer_model.dart';
import 'api_service.dart';

class CustomerService {
  final ApiService api = ApiService();

  Future<List<Customer>> getCustomers() async {
    final data = await api.get('customers');
    return data.map((json) => Customer.fromJson(json)).toList();
  }

  Future<void> addCustomer(Customer customer) async {
    await api.post('customers', customer.toJson());
  }
}
