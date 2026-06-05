import 'sale_item_model.dart';

class Sale {
  final int saleId;
  final int customerId;
  final String customerName;
  final int employeeId;
  final String employeeName;
  final String saleDate;
  final double totalAmount;
  final List<SaleItem> items;

  const Sale({
    required this.saleId,
    required this.customerId,
    required this.customerName,
    required this.employeeId,
    required this.employeeName,
    required this.saleDate,
    required this.totalAmount,
    required this.items,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final rawSaleDate = (json['sale_date'] ?? '').toString();

    return Sale(
      saleId: int.parse(json['sale_id'].toString()),
      customerId: int.parse((json['customer_id'] ?? 0).toString()),
      customerName: json['customer_name'] ?? '',
      employeeId: int.parse((json['employee_id'] ?? 0).toString()),
      employeeName: json['employee_name'] ?? '',
      saleDate: rawSaleDate.length >= 10
          ? rawSaleDate.substring(0, 10)
          : rawSaleDate,
      totalAmount: double.parse(json['total_amount'].toString()),
      items: rawItems
          .map((item) => SaleItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sale_id': saleId,
      'customer_id': customerId,
      'customer_name': customerName,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'sale_date': saleDate,
      'total_amount': totalAmount,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}
