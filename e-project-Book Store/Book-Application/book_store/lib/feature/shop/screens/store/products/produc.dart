import 'dart:convert';
import 'package:book_store/common/widgets/appbar/appbar.dart';
import 'package:book_store/common/widgets/products/custom_heading.dart';
import 'package:book_store/common/widgets/products/custom_search.dart';
import 'package:book_store/feature/shop/controller/NetworkHelper.dart';
import 'package:book_store/feature/shop/screens/home/home.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.id = '0'});
  final String id;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen>
    with SingleTickerProviderStateMixin {
  List booksSearchList = [];
  String bookName = '';

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Future<http.Response> _getBooksBySearch(String bookName) async {
    final http.Response response = await Network().postData({
      "name": bookName,
      "O": '0',
      "S": '16'
    }, '/getBookByName.php');

    var res = jsonDecode(response.body);
    setState(() {
      booksSearchList = res['books'];
    });
    _controller.forward(); // Animate items after fetching
    return response;
  }

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnimation =
        Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnimation =
        Tween<double>(begin: 0.95, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _getBooksBySearch(bookName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        id: widget.id,
        showDefaultLeading: true,
        actions: [
          CustomCartWidget(
            id: widget.id,
            onPressed: () {},
          )
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(TSizes.defultSpace),
              child: Column(
                children: [
                  const CustomHeadingWidget(
                    title: 'All Products',
                    btnText: '',
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields),
                  SearchWidget(
                    onChanged: (val) {
                      _getBooksBySearch(val);
                    },
                    onPressedFn: () {},
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields),
                  booksSearchList.isNotEmpty
                      ? AnimatedGrid(
                          items: booksSearchList,
                          id: widget.id,
                        )
                      : const Center(
                          child: Text("No products found"),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// AnimatedGrid widget for fade + scale animation of grid items
class AnimatedGrid extends StatefulWidget {
  final List items;
  final String id;

  const AnimatedGrid({super.key, required this.items, required this.id});

  @override
  State<AnimatedGrid> createState() => _AnimatedGridState();
}

class _AnimatedGridState extends State<AnimatedGrid>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim =
        Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnim =
        Tween<double>(begin: 0.95, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.7),
      itemCount: widget.items.length,
      itemBuilder: (context, index) {
        final book = widget.items[index];
        return FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: GestureDetector(
              onTapDown: (_) => _controller.reverse(),
              onTapUp: (_) => _controller.forward(),
              child: AnimatedScale(
                scale: 1.0,
                duration: const Duration(milliseconds: 200),
                child: HomeGridViewWidget(booksList: [book], id: widget.id),
              ),
            ),
          ),
        );
      },
    );
  }
}
