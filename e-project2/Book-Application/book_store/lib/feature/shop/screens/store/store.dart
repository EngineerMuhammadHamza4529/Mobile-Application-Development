import 'package:book_store/common/widgets/appbar/appbar.dart';
import 'package:book_store/common/widgets/products/horizontal_card.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class StoreScreeen extends StatefulWidget {
  const StoreScreeen({super.key});

  @override
  State<StoreScreeen> createState() => _StoreScreeenState();
}

class _StoreScreeenState extends State<StoreScreeen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation =
        Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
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
        actions: [CustomCartWidget()],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
        child: ListView.builder(
          itemCount: 2,
          itemBuilder: (_, index) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: const HorizontalCardWidget(list: {},),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
