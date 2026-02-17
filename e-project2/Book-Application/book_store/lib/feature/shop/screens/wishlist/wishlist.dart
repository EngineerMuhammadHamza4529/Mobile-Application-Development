import 'dart:convert';
import 'dart:ui';
import 'package:book_store/bottom_navigation.dart';
import 'package:book_store/common/widgets/appbar/appbar.dart';
import 'package:book_store/common/widgets/products/custom_heading.dart';
import 'package:book_store/feature/shop/screens/home/home.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../controller/NetworkHelper.dart';

class WishListScreen extends StatefulWidget {
  const WishListScreen({super.key, this.userId = ''});
  final String userId;

  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen>
    with SingleTickerProviderStateMixin {
  List wishlistItems = [];
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Future<http.Response> _getWishlistItems() async {
    final http.Response response =
        await Network().postData({"id": widget.userId}, '/getFavItemByCusId.php');

    var res = jsonDecode(response.body);
    setState(() {
      wishlistItems = res['wishlist_items'];
    });

    _controller.forward(); // Animate after data is loaded
    return response;
  }

  @override
  void initState() {
    super.initState();
    _getWishlistItems();

    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              backgroundColor:
                  (isDark ? Colors.black.withOpacity(0.5) : Colors.white.withOpacity(0.5)),
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Iconsax.arrow_circle_left),
                onPressed: () {
                  final route = MaterialPageRoute(
                      builder: (context) => ProductTabPage(
                            id: widget.userId != '' ? widget.userId : '0',
                            title: wishlistItems.isNotEmpty
                                ? wishlistItems[0]['Name']
                                : "Guest",
                          ));
                  Navigator.push(context, route);
                },
              ),
              actions: [CustomCartWidget(id: widget.userId)],
            ),
          ),
        ),
      ),
      body: wishlistItems.isNotEmpty
          ? FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomHeadingWidget(
                        title:
                            "${wishlistItems[0]['Name']} 's Wishlist ",
                        btnText: '',
                      ),
                      const SizedBox(height: TSizes.spaceBtwSections),
                      HomeGridViewWidget(
                          booksList: wishlistItems, id: widget.userId),
                    ],
                  ),
                ),
              ),
            )
          : Center(
              child: AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Iconsax.heart, size: 80, color: Colors.grey),
                    const SizedBox(height: 20),
                    Text(
                      "Your Wishlist is Empty",
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
