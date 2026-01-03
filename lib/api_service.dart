import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';
import 'category.dart';
import 'order_item.dart';

class ApiService {
  static const String baseUrl = 'http://elitetechh.atwebpages.com/public_html';
  static const String apiKey = 'elite123';


  static Future<List<Product>> fetchProducts() async {
    final url = Uri.parse('$baseUrl/getProducts.php?key=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      List jsonData = jsonDecode(response.body);
      return jsonData.map((p) => Product.fromJson(p)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }


  static Future<List<Category>> fetchCategories() async {
    final url = Uri.parse('$baseUrl/getCategories.php?key=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      List jsonData = jsonDecode(response.body);
      return jsonData.map((c) => Category.fromJson(c)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }


  static Future<Product> fetchProductById(int id) async {
    final url = Uri.parse('$baseUrl/getProduct.php?key=$apiKey&id=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Product.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load product');
    }
  }


  static Future<int> placeOrder({
    required int userId,
    required double totalPrice,
    required List<OrderItem> items,
  }) async {
    final url = Uri.parse('$baseUrl/addOrder.php?key=$apiKey');


    Map<String, int> itemsMap = {};
    for (var item in items) {
      itemsMap[item.productId.toString()] = item.quantity;
    }

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'total_price': totalPrice,
        'items': itemsMap,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return data['order_id'];
      } else {
        throw Exception(data['error']);
      }
    } else {
      throw Exception('Failed to place order');
    }
  }
}