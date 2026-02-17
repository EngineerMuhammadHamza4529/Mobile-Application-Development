import 'dart:convert';
import 'dart:ui';
import 'package:book_store/common/widgets/appbar/appbar.dart';
import 'package:book_store/common/widgets/products/custom_heading.dart';
import 'package:book_store/feature/shop/screens/home/home.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../controller/NetworkHelper.dart';

class AuthorDetail extends StatefulWidget {
  const AuthorDetail({super.key, required this.authorId, this.id = '0'});
  final String authorId;
  final String id;
  @override
  State<AuthorDetail> createState() => _AuthorDetailState();
}

class _AuthorDetailState extends State<AuthorDetail>
    with SingleTickerProviderStateMixin {
  List authorList = [];
  List booksbyAuthor = [];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Future<http.Response> _getAuthorDetail() async {
    final http.Response response =
        await Network().postData({"id": widget.authorId}, '/getAuthorById.php');

    var res = jsonDecode(response.body);
    setState(() {
      authorList = res['Author'];
    });

    _controller.forward(); // Animate after data is loaded
    return response;
  }

  Future<http.Response> _getBooksByAuthor() async {
    final http.Response response =
        await Network().postData({"id": widget.authorId}, '/getBookByAuthId.php');

    var res = jsonDecode(response.body);
    setState(() {
      booksbyAuthor = res['books'];
    });
    return response;
  }

  @override
  void initState() {
    super.initState();
    _getAuthorDetail();
    _getBooksByAuthor();

    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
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
    if (authorList.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(
        showDefaultLeading: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomHeadingWidget(
                      title: authorList[0]['author_name'], btnText: ''),
                  const SizedBox(height: TSizes.spaceBtwInputFields),
                  GestureDetector(
                    onTapDown: (_) => _controller.reverse(),
                    onTapUp: (_) => _controller.forward(),
                    child: AnimatedScale(
                      scale: _controller.value < 1 ? 0.95 : 1,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(200)),
                            boxShadow: [
                              BoxShadow(
                                  color: Color.fromARGB(255, 64, 64, 64),
                                  offset: Offset(5, 5),
                                  blurRadius: 10)
                            ]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(200),
                          child: Image.asset(
                            'assets/images/Authors/${authorList[0]['image_url']}',
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),
                  Text(
                    '${authorList[0]['bio']}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),
                  CustomHeadingWidget(
                      title: "${authorList[0]['author_name']}'s books", btnText: ''),
                  AnimatedList(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    initialItemCount: booksbyAuthor.length,
                    itemBuilder: (context, index, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: animation,
                          child: HomeGridViewWidget(
                              booksList: [booksbyAuthor[index]],
                              id: widget.id),
                        ),
                      );
                    },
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
