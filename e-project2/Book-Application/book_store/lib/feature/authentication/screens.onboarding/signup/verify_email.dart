import '/common/widgets/success_screen/success_screen.dart';
import '/feature/authentication/screens.onboarding/login/login.dart';
import '/utils/constants/image_strings.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import '/utils/helpers/helper_function.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // entrance
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    setState(() => _busy = true);
    // Small UX pause / you can call your verify API here
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _busy = false);

    // Navigate to success screen just like original flow
    Get.to(() => SuccessSreen(
          image: TImages.verifyComplete,
          title: TText.verifyComplete,
          subTitle: TText.verifyCompleteSubtitle,
          onPressed: () => Get.to(() => const LoginScreen()),
        ));
  }

  void _onResend() {
    // Hook your resend-email API call here.
    // For now show a SnackBar to indicate action.
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Verification email resent'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final screenW = THelperFunctions.getScreenWidth();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(CupertinoIcons.clear),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defultSpace),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Animated image with subtle scale (Hero-ready)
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
                      TText.verifyEmailTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: TSizes.spcBtwItems),

                    Text(
                      'support@farooq.com',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: TSizes.spcBtwItems),

                    Text(
                      TText.verifyEmailSubTitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: TSizes.spaceBtwSections),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: _busy ? null : _onContinue,
                          style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          child: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text(TText.tContinueBtn)),
                    ),

                    const SizedBox(height: TSizes.spcBtwItems),

                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                          onPressed: _busy ? null : _onResend,
                          child: const Text(TText.resendEmail)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
