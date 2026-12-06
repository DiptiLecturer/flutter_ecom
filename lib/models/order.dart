class Order {
  final int? id;
  final String orderDate;
  final double totalAmount;
  final int totalQuantity;
  final String paymentMethod;
  final String phone;
  final List<Map<String, dynamic>> items;

  Order({
    this.id,
    required this.orderDate,
    required this.totalAmount,
    required this.totalQuantity,
    required this.paymentMethod,
    required this.phone,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderDate': orderDate,
      'totalAmount': totalAmount,
      'totalQuantity': totalQuantity,
      'paymentMethod': paymentMethod,
      'phone': phone,
    };
  }

  factory Order.fromMap(
      Map<String, dynamic> map,
      List<Map<String, dynamic>> items,
      ) {
    return Order(
      id: map['id'],
      orderDate: map['orderDate'],
      totalAmount: (map['totalAmount'] as num).toDouble(),
      totalQuantity: map['totalQuantity'],
      paymentMethod: map['paymentMethod'],
      phone: map['phone'],
      items: items,
    );
  }
}
