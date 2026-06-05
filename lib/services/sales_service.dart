import '../models/sale_model.dart';
import 'api_service.dart';

class SalesService {
  final ApiService api = ApiService();

  Future<List<Sale>> getSales() async {
    final data = await api.get('sales');
    return data.map((json) => Sale.fromJson(json)).toList();
  }

  Future<void> addSale({
    required int customerId,
    required int employeeId,
    required int productId,
    required int quantity,
    required double unitPrice,
  }) async {
    await api.post('sales', {
      'customer_id': customerId,
      'employee_id': employeeId,
      'items': [
        {
          'product_id': productId,
          'quantity': quantity,
          'unit_price': unitPrice,
        },
      ],
    });
  }
}
