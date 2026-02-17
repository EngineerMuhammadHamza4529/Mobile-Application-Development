import '/common/styles/spapcing_style.dart';
import '/common/widgets/login_signup/custom_divider.dart';
import '/common/widgets/login_signup/social_icon_widget.dart';
import '/feature/authentication/screens.onboarding/login/widgets/form_header.dart';
import '/feature/authentication/screens.onboarding/login/widgets/main_form.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: TSpacingStyle.paddingWithAppBarHeight,
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  children: [
                    // header with slight scale for impact
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final scale = 0.96 + (_controller.value * 0.08);
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: const LoginHeader(),
                    ),

                    const SizedBox(height: TSizes.spaceBtwSections),

                    // main form in a card
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        child: Column(
                          children: const [
                            LoginForm(),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: TSizes.spaceBtwSections),

                    const TCustomDivider(dividerText: TText.orSignInWith),

                    const SizedBox(height: TSizes.spaceBtwSections),

                    // social icons with subtle entrance delay
                    AnimatedOpacity(
                      opacity: _controller.value > 0.5 ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const TSocialIcons(),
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
