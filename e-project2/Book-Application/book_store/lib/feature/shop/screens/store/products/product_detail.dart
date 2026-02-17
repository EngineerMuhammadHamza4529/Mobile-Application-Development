import 'dart:convert';
import 'package:book_store/common/widgets/appbar/appbar.dart';
import 'package:book_store/common/widgets/products/custom_heading.dart';
import 'package:book_store/feature/shop/screens/store/authors/authors.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../controller/NetworkHelper.dart';

class ProductDetail extends StatefulWidget {
  const ProductDetail({super.key, required this.bookId, this.id = '0'});
  final String bookId;
  final String id;

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail>
    with SingleTickerProviderStateMixin {
  List booksSearchList = [];
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Future<http.Response> _getBookDetail() async {
    final http.Response response = await Network().postData({
      "id": widget.bookId
    }, '/getBookById.php');

    var res = jsonDecode(response.body);
    setState(() {
      booksSearchList = res['books'];
    });

    _controller.forward(); // Animate after data load
    return response;
  }

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _getBookDetail();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        showDefaultLeading: true,
      ),
      body: booksSearchList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
                  child: Column(
                    children: [
                      CustomHeadingWidget(
                        title: booksSearchList[0]['author_name'],
                        btnText: 'Author detail',
                        btnOnPressed: () {
                          final route = MaterialPageRoute(
                              builder: (context) => AuthorDetail(
                                  authorId: '${booksSearchList[0]['AuthorID']}',
                                  id: widget.id));
                          Navigator.push(context, route);
                        },
                      ),
                      const SizedBox(height: TSizes.spaceBtwInputFields),
                      GestureDetector(
                        onTapDown: (_) => _controller.reverse(),
                        onTapUp: (_) => _controller.forward(),
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 150),
                          scale: 1.0,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: const BoxDecoration(
                                color: Color.fromARGB(255, 255, 255, 255),
                                borderRadius: BorderRadius.all(Radius.circular(200)),
                                boxShadow: [
                                  BoxShadow(
                                      color: Color.fromARGB(255, 64, 64, 64),
                                      offset: Offset(5, 5),
                                      blurRadius: 10)
                                ]),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(200),
                              child: Image(
                                width: 200,
                                height: 200,
                                image: AssetImage(
                                    'assets/images/Products/${booksSearchList[0]['ImageURL']}'),
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: TSizes.spaceBtwSections),
                      SlideTransition(
                        position: Tween<Offset>(
                                begin: const Offset(0, 0.2), end: Offset.zero)
                            .animate(CurvedAnimation(
                                parent: _controller, curve: Curves.easeOut)),
                        child: Text(
                          '${booksSearchList[0]['description']}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge,
                          maxLines: 10,
                        ),
                      ),
                      const SizedBox(height: TSizes.spaceBtwSections),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
