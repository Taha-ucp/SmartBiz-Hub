class Customer {
  final int customerId;
  final String fullName;
  final String email;
  final String phone;
  final String address;

  const Customer({
    required this.customerId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json['customer_id'],
      fullName: json['full_name'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }
}
