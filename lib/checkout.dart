class CheckoutPage extends StatefulWidget {
  @override
  _CheckoutPageState createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  double totalPrice = 100; // example


  Future<void> placeOrder() async {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    Map<String, int> items = {"1": 2, "3": 1};

    final response = await http.post(
      Uri.parse(
        "http://khodorrifai.atwebpages.com/public_html/checkout.php?key=elite123",
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": 1,
        "total_price": totalPrice,
        "items": items,
      }),
    );

    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Order placed! ID: ${data['order_id']}")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['error'] ?? "Failed to place order")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Checkout")),
      body: Column(
        children: [
          TextField(controller: nameController, decoration: InputDecoration(hintText: "Name")),
          TextField(controller: phoneController, decoration: InputDecoration(hintText: "Phone")),
          TextField(controller: addressController, decoration: InputDecoration(hintText: "Address")),
          ElevatedButton(
            onPressed: placeOrder, // <-- call it here
            child: Text("Place Order"),
          ),
        ],
      ),
    );
  }
}