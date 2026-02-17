import 'dart:convert';
import 'package:book_store/common/widgets/products/horizontal_card.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../controller/NetworkHelper.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.id = '0'});
  final String id;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List booksSearchList = [];

  Future<http.Response> _getOrdersItem() async {
    final http.Response response = await Network().postData({
      "id": widget.id,
    }, '/getOrderItemByCusId.php');

    setState(() {
      var res = jsonDecode(response.body);
      booksSearchList = res['Orders_items'];
    });
    return response;
  }

  @override
  void initState() {
    super.initState();
    _getOrdersItem();
  }

  // ---------- POPUP FORM FUNCTION ----------
  void _showCheckoutForm(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Enter Your Details'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter your name' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter your phone number' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter your address' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                Navigator.pop(context);
                _showSuccessPopup(context);
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  // ---------- SUCCESS POPUP FUNCTION ----------
  void _showSuccessPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Order Placed Successfully!',
          style: TextStyle(color: Colors.green),
        ),
        content: const Text(
          'Thank you for your purchase. Your order is being processed.',
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // close popup
                // Optionally clear cart or navigate
              },
              child: const Text('OK'),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- MAIN UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Cart Screen",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          booksSearchList.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ElevatedButton(
                    onPressed: () => _showCheckoutForm(context),
                    child: const Text('CheckOut'),
                  ),
                )
              : const SizedBox(),
        ],
      ),
      body: booksSearchList.isNotEmpty
          ? Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
              child: ListView.builder(
                itemCount: booksSearchList.length,
                itemBuilder: (_, index) {
                  final book = booksSearchList[index];
                  return HorizontalCardWidget(
                    showDelete: true,
                    list: book,
                    id: widget.id,
                  );
                },
              ),
            )
          : Center(
              child: Text(
                'Cart is Empty',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
    );
  }
}
