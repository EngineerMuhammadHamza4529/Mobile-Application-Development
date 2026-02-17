import '/common/styles/spapcing_style.dart';
import '/feature/authentication/screens.onboarding/login/login.dart';
import '/utils/constants/image_strings.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import '/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class RestPassword extends StatefulWidget {
  const RestPassword({super.key});

  @override
  State<RestPassword> createState() => _RestPasswordState();
}

class _RestPasswordState extends State<RestPassword> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToLogin() async {
    setState(() => _busy = true);
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() => _busy = false);
    Get.to(() => const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    final screenW = THelperFunctions.getScreenWidth();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [IconButton(onPressed: () => Get.back(), icon: const Icon(Iconsax.close_square))],
      ),
      body: Padding(
        padding: TSpacingStyle.paddingWithAppBarHeight,
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final scale = 0.95 + (_controller.value * 0.08);
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: SizedBox(
                    width: screenW * 0.6,
                    child: const Image(image: AssetImage(TImages.emailSend)),
                  ),
                ),

                const SizedBox(height: TSizes.spaceBtwSections),

                Text(
                  TText.resetPassDone,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: TSizes.spcBtwItems),

                Text(
                  TText.resetPassDoneSubTitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: TSizes.spaceBtwSections),

                SizedBox(
                  width: double.infinity,
                  child: AnimatedOpacity(
                    opacity: _controller.value > 0.6 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: ElevatedButton(
                      onPressed: _busy ? null : _goToLogin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text(TText.tContinueBtn),
                    ),
                  ),
                ),

                const SizedBox(height: TSizes.spcBtwItems),

                TextButton(
                  onPressed: _busy ? null : () => Get.to(() => const LoginScreen()),
                  child: const Text(TText.resendEmail),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
