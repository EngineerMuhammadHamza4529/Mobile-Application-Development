import 'dart:convert';

import 'package:book_store/feature/shop/screens/addToCart/addto_cart.dart';
import 'package:book_store/utils/constants/colors.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../../feature/shop/controller/NetworkHelper.dart';

class HorizontalCardWidget extends StatefulWidget {
  const HorizontalCardWidget({
    super.key,
    required this.list,
    this.id = '0',
    this.showDelete = false,
  });
  final Map<String, dynamic> list;
  final String id;
  final bool showDelete;

  @override
  State<HorizontalCardWidget> createState() => _HorizontalCardWidgetState();
}

class _HorizontalCardWidgetState extends State<HorizontalCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  bool _isDeleting = false;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();

    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    // play entrance
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<http.Response> _addToCart() async {
    setState(() => _isAdding = true);
    final http.Response response = await Network().postData({
      "bkId": "${widget.list['BookID']}",
      "cusId": widget.id,
      "price": "${widget.list['Price']}",
      "quantity": '1',
    }, '/insert_order_items.php');

    // no UI-blocking parse here; just optimistic navigation handled by caller
    setState(() => _isAdding = false);
    return response;
  }

  Future<http.Response> _deleteToCart() async {
    setState(() => _isDeleting = true);
    final http.Response response = await Network().postData({
      "id": "${widget.list['orderId']}",
    }, '/remove_order_items.php');

    setState(() => _isDeleting = false);
    return response;
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Confirmation',
            style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Do you really want to delete this cart item?",
            style: TextStyle(color: Colors.black, fontSize: 14),
          ),
          actions: [
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Cancel')),
                ),
                const SizedBox(width: TSizes.spaceBtwInputFields),
                SizedBox(
                  width: 120,
                  child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _deleteToCart();
                        // navigate back to cart to refresh
                        final route = MaterialPageRoute(builder: (context) => CartScreen(id: widget.id));
                        Navigator.pushReplacement(context, route);
                      },
                      child: _isDeleting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Delete')),
                ),
              ],
            )
          ],
        );
      },
    );
  }

  Widget _buildImage(double height) {
    final imageName = widget.list['ImageURL']?.toString() ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: height,
        width: (height * 0.7),
        color: Colors.grey.shade100,
        child: imageName.isNotEmpty
            ? Image.asset(
                'assets/images/Products/$imageName',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(child: Icon(Iconsax.book)),
              )
            : const Center(child: Icon(Iconsax.book)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // safe getters with fallback
    final title = widget.list['Title']?.toString() ?? 'Untitled';
    final desc = widget.list['description']?.toString() ?? '';
    final quantity = widget.list['Quantity']?.toString() ?? '0';
    final price = widget.list['Price']?.toString() ?? '0';
    final total = widget.list['TotalPrice']?.toString() ?? price;

    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          color: isDark ? TColors.darkerGrey : Colors.white,
          child: Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                _buildImage(120),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: TSizes.spaceBtwInputFields),
                      Text(desc,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: TSizes.spaceBtwInputFields),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Qty: $quantity', style: Theme.of(context).textTheme.bodyMedium),
                          Row(
                            children: [
                              if (widget.showDelete)
                                IconButton(
                                  onPressed: _showDeleteConfirmation,
                                  icon: const Icon(Iconsax.trash),
                                ),
                              IconButton(
                                onPressed: _isAdding
                                    ? null
                                    : () async {
                                        await _addToCart();
                                        final route = MaterialPageRoute(builder: (context) => CartScreen(id: widget.id));
                                        Navigator.push(context, route);
                                      },
                                icon: _isAdding ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Iconsax.add),
                              ),
                              IconButton(
                                onPressed: () {
                                  // you can implement decrease behavior here
                                },
                                icon: const Icon(Icons.remove),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(price, style: Theme.of(context).textTheme.titleSmall),
                          Text('Total: $total', style: Theme.of(context).textTheme.bodyLarge),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
