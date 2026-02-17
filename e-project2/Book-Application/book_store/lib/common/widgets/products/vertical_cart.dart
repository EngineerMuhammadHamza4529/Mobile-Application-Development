import 'dart:convert';

import 'package:book_store/feature/authentication/screens.onboarding/login/login.dart';
import 'package:book_store/feature/shop/screens/addToCart/addto_cart.dart';
import 'package:book_store/feature/shop/screens/wishlist/wishlist.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../../feature/shop/controller/NetworkHelper.dart';

class VerticalCardWidget extends StatefulWidget {
  const VerticalCardWidget({
    super.key,
    required this.book,
    required this.onTap,
    required this.showheartIconFn,
    this.id = '0',
  });
  final Map<String, dynamic> book;
  final VoidCallback onTap;
  final VoidCallback showheartIconFn;
  final String id;
  @override
  State<VerticalCardWidget> createState() => _VericalCardState();
}

class _VericalCardState extends State<VerticalCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  bool _addingToCart = false;
  bool _addingToWishlist = false;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<http.Response> _addToCart() async {
    setState(() => _addingToCart = true);
    final http.Response response = await Network().postData({
      "bkId": "${widget.book['BookID']}",
      "cusId": widget.id,
      "price": "${widget.book['Price']}",
      "quantity": '1',
    }, '/insert_order_items.php');

    try {
      final res = jsonDecode(response.body);
      final msg = res['msg'] ?? 'Added to cart';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add to cart'), behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _addingToCart = false);
    }

    return response;
  }

  Future<http.Response> _addToWishlist() async {
    setState(() => _addingToWishlist = true);
    final http.Response response = await Network().postData({
      "bkId": "${widget.book['BookID']}",
      "cusId": widget.id,
    }, '/insert_wishlist_items.php');

    try {
      final res = jsonDecode(response.body);
      final msg = res['msg'] ?? 'Added to wishlist';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add to wishlist'), behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _addingToWishlist = false);
    }

    return response;
  }

  void _showLoginPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Please login'),
        content: const Text('You must be logged in to use this feature.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              final route = MaterialPageRoute(builder: (context) => const LoginScreen());
              Navigator.push(context, route);
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final img = widget.book['images'] ?? widget.book['ImageURL'] ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: img.toString().isNotEmpty
          ? Image.asset('assets/images/Products/$img', fit: BoxFit.cover, height: 160, width: double.infinity, errorBuilder: (_, __, ___) => const Icon(Iconsax.book))
          : Container(height: 160, color: Colors.grey.shade200, child: const Icon(Iconsax.book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final title = widget.book['Title']?.toString() ?? 'Untitled';
    final price = widget.book['Price']?.toString() ?? '0';
    final authorName = widget.book['author_name']?.toString() ?? widget.book['name']?.toString() ?? '';

    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          color: isDark ? Colors.grey[850] : Colors.white,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: _buildImage()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: Text(authorName, style: Theme.of(context).textTheme.labelLarge)),
                          Text(price, style: Theme.of(context).textTheme.titleSmall),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: widget.id != '0'
                                ? () async {
                                    await _addToWishlist();
                                    final route = MaterialPageRoute(builder: (context) => WishListScreen(userId: widget.id));
                                    Navigator.push(context, route);
                                  }
                                : () => _showLoginPrompt(),
                            icon: _addingToWishlist ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Iconsax.heart, color: Colors.red),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: widget.id != '0'
                                ? () async {
                                    await _addToCart();
                                    final route = MaterialPageRoute(builder: (context) => CartScreen(id: widget.id));
                                    Navigator.push(context, route);
                                  }
                                : () => _showLoginPrompt(),
                            icon: _addingToCart ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Iconsax.add_square),
                          ),
                        ],
                      )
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
