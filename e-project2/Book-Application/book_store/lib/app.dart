import 'dart:ui';
import 'package:flutter/material.dart';
import './utils/constants/sizes.dart';

class CMyAppPage extends StatefulWidget {
  const CMyAppPage({super.key, required this.title});
  final String title;

  @override
  State<CMyAppPage> createState() => _CMyAppPageState();
}

class _CMyAppPageState extends State<CMyAppPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool obsText = true;
  bool checkBoxState = false;
  bool _submitting = false;

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.98, end: 1.0).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutBack));
    Future.delayed(const Duration(milliseconds: 70), () {
      if (mounted) _anim.forward();
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    emailCtrl.dispose();
    passController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 900)); // simulate work
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Form submitted'), behavior: SnackBarBehavior.floating));
  }

  InputDecoration _inputDecoration({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey[900] : Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final cardWidth = width > 720 ? 600.0 : width * 0.92;

    return Scaffold(
      // background with subtle gradient to make glass pop
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: theme.brightness == Brightness.dark
                ? [Colors.black, Colors.grey.shade900]
                : [Colors.blue.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: cardWidth),
                    child: Stack(
                      children: [
                        // Glass card background
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.cardColor.withOpacity(0.56),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.dividerColor.withOpacity(0.12),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.12),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  )
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // header
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundColor: theme.colorScheme.primary,
                                        child: Text('BS', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 14),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(widget.title.isEmpty ? 'Welcome' : widget.title, style: theme.textTheme.headlineSmall),
                                          const SizedBox(height: 2),
                                          Text('Sign in to continue', style: theme.textTheme.bodySmall),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: TSizes.spaceBtwSections),

                                  // form
                                  Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        TextFormField(
                                          controller: emailCtrl,
                                          decoration: _inputDecoration(label: 'Email', icon: Icons.email),
                                          keyboardType: TextInputType.emailAddress,
                                          validator: (v) {
                                            if (v == null || v.trim().isEmpty) return 'Please enter email';
                                            if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$').hasMatch(v.trim())) return 'Enter a valid email';
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: TSizes.spaceBtwInputFields),
                                        TextFormField(
                                          controller: passController,
                                          obscureText: obsText,
                                          decoration: InputDecoration(
                                            labelText: 'Password',
                                            prefixIcon: const Icon(Icons.lock),
                                            filled: true,
                                            fillColor: theme.brightness == Brightness.dark ? Colors.grey[900] : Colors.white,
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                                            suffixIcon: GestureDetector(
                                              onTap: () => setState(() => obsText = !obsText),
                                              child: AnimatedSwitcher(
                                                duration: const Duration(milliseconds: 220),
                                                transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                                                child: Icon(
                                                  obsText ? Icons.visibility_off : Icons.visibility,
                                                  key: ValueKey<bool>(obsText),
                                                ),
                                              ),
                                            ),
                                          ),
                                          validator: (v) {
                                            if (v == null || v.isEmpty) return 'Please enter password';
                                            if (v.length < 6) return 'Password too short';
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: TSizes.spcBtwItems),

                                        // buttons row
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: ElevatedButton(
                                                onPressed: _submitting ? null : _onSubmit,
                                                style: ElevatedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                ),
                                                child: AnimatedSwitcher(
                                                  duration: const Duration(milliseconds: 300),
                                                  child: _submitting
                                                      ? const SizedBox(key: ValueKey('progress'), width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                                      : const Text('Sign In', key: ValueKey('text')),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            OutlinedButton(
                                              onPressed: () {
                                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Secondary action')));
                                              },
                                              child: const Text('Help'),
                                              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18)),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: TSizes.spcBtwItems),

                                        // checkbox + remember text
                                        GestureDetector(
                                          onTap: () => setState(() => checkBoxState = !checkBoxState),
                                          child: Row(
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(milliseconds: 220),
                                                width: 26,
                                                height: 26,
                                                decoration: BoxDecoration(
                                                  color: checkBoxState ? theme.colorScheme.primary : Colors.transparent,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: theme.disabledColor),
                                                ),
                                                child: checkBoxState ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
                                              ),
                                              const SizedBox(width: 12),
                                              Text('Remember me', style: theme.textTheme.bodyMedium),
                                              const Spacer(),
                                              TextButton(
                                                onPressed: () {
                                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Forgot password tapped')));
                                                },
                                                child: const Text('Forgot?'),
                                              )
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: TSizes.spcBtwItems),

                                        // chips (responsive)
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: const [
                                              InputChip(label: Text("One")),
                                              Chip(label: Text("Two")),
                                              Chip(label: Text("Three")),
                                              Chip(label: Text("Four")),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: TSizes.spaceBtwSections / 2),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),

                        // tiny floating help icon
                        Positioned(
                          right: 12,
                          top: 12,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Help tapped'))),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(color: theme.cardColor.withOpacity(0.6), shape: BoxShape.circle),
                                child: Icon(Icons.info_outline, size: 18, color: theme.iconTheme.color),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
