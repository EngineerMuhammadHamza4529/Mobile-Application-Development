import '/common/styles/spapcing_style.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import '/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class SuccessSreen extends StatefulWidget {
  const SuccessSreen({super.key, required this.image, required this.title, required this.subTitle, required this.onPressed});

  final String image , title , subTitle;
  final VoidCallback onPressed;

  @override
  State<SuccessSreen> createState() => _SuccessSreenState();
}

class _SuccessSreenState extends State<SuccessSreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // start after a tiny delay
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = THelperFunctions.getScreenWidth();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: TSpacingStyle.paddingWithAppBarHeight * 2,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // animated image with subtle scale
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final scale = 0.9 + (_controller.value * 0.12);
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: SizedBox(
                      width: screenW * 0.6,
                      child: Hero(
                        tag: widget.image,
                        child: Image(image: AssetImage(widget.image)),
                      ),
                    ),
                  ),

                  const SizedBox(height: TSizes.spaceBtwSections),

                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: TSizes.spcBtwItems),
                  Text(
                    widget.subTitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: TSizes.spaceBtwSections),

                  SizedBox(
                    width: double.infinity,
                    child: AnimatedOpacity(
                      opacity: _controller.value >= 0.9 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: ElevatedButton(
                        onPressed: widget.onPressed,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        child: const Text(TText.tContinueBtn),
                      ),
                    ),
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
