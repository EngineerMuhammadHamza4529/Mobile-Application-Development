import '/utils/constants/colors.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class TermsAndConditions extends StatefulWidget {
  const TermsAndConditions({super.key});

  @override
  State<TermsAndConditions> createState() => _TermsAndConditionsState();
}

class _TermsAndConditionsState extends State<TermsAndConditions>
    with SingleTickerProviderStateMixin {
  bool _agreed = true;

  late final AnimationController _ctl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scaleAnim = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _ctl, curve: Curves.easeOutBack),
    );
    _fadeAnim = CurvedAnimation(parent: _ctl, curve: Curves.easeIn);
    if (_agreed) _ctl.value = 1.0;
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _toggleAgree() {
    setState(() {
      _agreed = !_agreed;
      if (_agreed) {
        _ctl.forward();
      } else {
        _ctl.reverse();
      }
    });
  }

  void _showTermsDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        content: SingleChildScrollView(child: Text(body, style: Theme.of(context).textTheme.bodyMedium)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _toggleAgree,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: _agreed ? TColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: TColors.grey),
              ),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: _agreed
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        const SizedBox(width: TSizes.spcBtwItems),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: TText.isAgree, style: Theme.of(context).textTheme.bodySmall),
                TextSpan(
                  text: ' ${TText.privacyPolicy} ',
                  style: Theme.of(context).textTheme.bodyMedium!.apply(
                        color: TColors.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: TColors.primary,
                      ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      _showTermsDialog('Privacy Policy', 'Privacy policy content goes here. Replace with your real policy text or navigate to a page.');
                    },
                ),
                TextSpan(text: TText.and, style: Theme.of(context).textTheme.bodySmall),
                TextSpan(
                  text: ' ${TText.termsOfUse} ',
                  style: Theme.of(context).textTheme.bodyMedium!.apply(
                        color: TColors.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: TColors.primary,
                      ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      _showTermsDialog('Terms of Use', 'Terms of use content goes here. Replace with your real terms or navigate to a page.');
                    },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
