import '/common/widgets/login_signup/custom_divider.dart';
import '/common/widgets/login_signup/social_icon_widget.dart';
// import '/feature/authentication/screens.onboarding/signup/widgets/sign_up_button.dart';
import '/feature/authentication/screens.onboarding/signup/widgets/signup_form.dart';
import '/feature/authentication/screens.onboarding/signup/widgets/signup_title.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // small entrance delay
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimatedHeader() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 0.96 + (_controller.value * 0.08);
        return Transform.scale(scale: scale, child: child);
      },
      child: const SignUpTitle(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: TSizes.spcBtwItems),
                    Center(child: _buildAnimatedHeader()),
                    const SizedBox(height: TSizes.spaceBtwSections),

                    // Card-wrapped form to match app style
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: const SignUpForm(),
                      ),
                    ),

                    const SizedBox(height: TSizes.spaceBtwInputFields),

                    // Divider (animated subtly by opacity)
                    AnimatedOpacity(
                      opacity: _controller.value > 0.3 ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const TCustomDivider(dividerText: TText.orSignUpWith),
                    ),

                    const SizedBox(height: TSizes.spaceBtwSections),

                    // Social icons with delayed fade
                    AnimatedOpacity(
                      opacity: _controller.value > 0.6 ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const TSocialIcons(),
                    ),

                    const SizedBox(height: TSizes.spaceBtwSections),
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
