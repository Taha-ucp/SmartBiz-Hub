import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  final ApiService api = ApiService();

  Future<List<Product>> getProducts() async {
    final data = await api.get('products');
    return data.map((json) => Product.fromJson(json)).toList();
  }

  Future<void> addProduct(Product product) async {
    await api.post('products', product.toJson());
  }
}
