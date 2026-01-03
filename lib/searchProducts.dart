import 'dart:convert' as convert;
import 'package:http/http.dart' as http;

const String searchURL = 'http://elitetechh.atwebpages.com/public_html/searchProducts.php';


class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String? image;
  final int categoryId;
  final int stock;

  Product(this.id, this.name, this.description, this.price, this.image, this.categoryId, this.stock);

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      int.parse(json['id']),
      json['name'],
      json['description'],
      double.parse(json['price']),
      json['image'],
      int.parse(json['category_id']),
      int.parse(json['stock']),
    );
  }
}


Future<List<Product>> searchProducts(String query) async {
  try {
    final url = Uri.parse('$searchURL?search=$query&key=elite123');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List jsonResponse = convert.jsonDecode(response.body);
      return jsonResponse.map((p) => Product.fromJson(p)).toList();
    } else {
      print('Error: ${response.statusCode}');
      return [];
    }
  } catch (e) {
    print('Error: $e');
    return [];
  }
}