import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EliteTech Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: HomeScreen(),
    );
  }
}


class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List products = [];
  List categories = [];
  List cart = [];
  TextEditingController searchController = TextEditingController();
  int? selectedCategoryId;

  final String baseUrl = 'http://elitetechh.atwebpages.com/public_html/';

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
  }


  Future<void> fetchCategories() async {
    try {
      final response =
      await http.get(Uri.parse('${baseUrl}getCategories.php?key=elite123'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          categories = data is List ? data : [];
        });
      }
    } catch (e) {
      print('Error fetching categories: $e');
    }
  }


  Future<void> fetchProducts({String? query, int? categoryId}) async {
    String url;
    if (query != null && query.isNotEmpty) {
      url = '${baseUrl}searchProducts.php?key=elite123&search=$query';
    } else if (categoryId != null) {
      url =
      '${baseUrl}getProductsByCategory.php?key=elite123&category_id=$categoryId';
    } else {
      url = '${baseUrl}getProducts.php?key=elite123';
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          products = data is List ? data : [];
        });
      }
    } catch (e) {
      print('Error fetching products: $e');
    }
  }


  void addToCart(product) {
    if (product['stock'] <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product out of stock')),
      );
      return;
    }

    setState(() {
      final index = cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        if (cart[index]['quantity'] < product['stock']) {
          cart[index]['quantity'] += 1;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Reached max stock for ${product['name']}')),
          );
        }
      } else {
        cart.add({
          'id': product['id'],
          'name': product['name'],
          'price': double.parse(product['price'].toString()),
          'quantity': 1
        });
      }
    });
  }


  void showCartDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            double total = cart.fold(
                0.0, (sum, item) => sum + (item['price'] * item['quantity']));

            return AlertDialog(
              title: Text('Cart'),
              content: cart.isEmpty
                  ? Text('Cart is empty')
                  : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...cart.map((item) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(item['name'])),
                        IconButton(
                          icon: Icon(Icons.remove),
                          onPressed: () {
                            setDialogState(() {
                              item['quantity'] -= 1;
                              if (item['quantity'] <= 0) {
                                cart.remove(item);
                              }
                            });
                            setState(() {});
                          },
                        ),
                        Text(item['quantity'].toString()),
                        IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () {
                            setDialogState(() {
                              item['quantity'] += 1;
                            });
                            setState(() {});
                          },
                        ),
                        Text(
                            '\$${(item['price'] * item['quantity']).toStringAsFixed(2)}'),
                      ],
                    );
                  }).toList(),
                  Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('\$${total.toStringAsFixed(2)}',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }


  void showCheckoutDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();

    double totalPrice = cart.fold(
        0.0, (sum, item) => sum + (item['price'] * item['quantity']));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Checkout'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: addressController,
                decoration: InputDecoration(labelText: 'Address'),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('\$${totalPrice.toStringAsFixed(2)}',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final lettersRegex = RegExp(r'^[a-zA-Z ]+$');
              final numbersRegex = RegExp(r'^[0-9]+$');

              if (nameController.text.isEmpty ||
                  phoneController.text.isEmpty ||
                  addressController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please fill in all details')),
                );
                return;
              }

              if (!lettersRegex.hasMatch(nameController.text)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Name must be letters only')),
                );
                return;
              }

              if (!numbersRegex.hasMatch(phoneController.text)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Phone must be numbers only')),
                );
                return;
              }

              if (!lettersRegex.hasMatch(addressController.text)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Address must be letters only')),
                );
                return;
              }

              Navigator.pop(context);
              checkout(
                name: nameController.text,
                phone: phoneController.text,
                address: addressController.text,
              );
            },
            child: Text('Place Order'),
          ),
        ],
      ),
    );
  }


  Future<void> checkout({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Cart is empty')));
      return;
    }

    Map<String, int> items = {};
    double totalPrice = 0;
    for (var item in cart) {
      items[item['id'].toString()] = item['quantity'];
      totalPrice += item['price'] * item['quantity'];
    }

    final body = {
      'user_id': 5,
      'total_price': totalPrice,
      'items': items,
      'name': name,
      'phone': phone,
      'address': address,
    };

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}checkout.php?key=elite123'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      print('Checkout response: ${response.body}');
      final data = json.decode(response.body);
      if (data['success'] == true) {
        // Deduct stock locally
        for (var item in cart) {
          final index = products.indexWhere((p) => p['id'] == item['id']);
          if (index != -1) {
            products[index]['stock'] -= item['quantity'];
            if (products[index]['stock'] < 0) products[index]['stock'] = 0;
          }
        }

        setState(() {
          cart = [];
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Order placed successfully!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Order failed: ${data['error'] ?? "Unknown"}')));
      }
    } catch (e) {
      print('Error placing order: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Order failed: $e')));
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('EliteTech Shop'),
        backgroundColor: Colors.black87,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart),
                onPressed: showCartDialog,
              ),
              if (cart.isNotEmpty)
                Positioned(
                  right: 5,
                  top: 5,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      cart.length.toString(),
                      style: TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () {
                    fetchProducts(query: searchController.text);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Container(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedCategoryId == category['id']
                          ? Colors.orange
                          : Colors.blueGrey,
                    ),
                    onPressed: () {
                      setState(() {
                        selectedCategoryId = category['id'];
                      });
                      fetchProducts(categoryId: category['id']);
                    },
                    child: Text(category['name']),
                  ),
                );
              },
            ),
          ),
          // Product list
          Expanded(
            child: products.isEmpty
                ? Center(child: Text('No products found'))
                : ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  margin:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: Icon(Icons.devices),
                    title: Text(product['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product['description'] ?? ''),
                        Text(
                            'Price: \$${product['price']} | Stock: ${product['stock']}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.add_shopping_cart),
                      onPressed: () {
                        addToCart(product);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: cart.isNotEmpty
          ? FloatingActionButton.extended(
        onPressed: showCheckoutDialog,
        label: Text('Checkout (${cart.length})'),
        icon: Icon(Icons.payment),
      )
          : null,
    );
  }
}