
class Product {
  final int pid;
  final String name;
  final int quantity;
  final double price;
  final int categoryId;

  Product({
    required this.pid,
    required this.name,
    required this.quantity,
    required this.price,
    required this.categoryId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      pid: int.parse(json['pid'].toString()),
      name: json['name'],
      quantity: int.parse(json['quantity'].toString()),
      price: double.parse(json['price'].toString()),
      categoryId: int.parse(json['cid'].toString()),
    );
  }
}