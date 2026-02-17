// import 'package:book_store/feature/authentication/screens.onboarding/signup/verify_email.dart';
import 'dart:convert';

import 'package:book_store/feature/authentication/screens.onboarding/login/login.dart';
import 'package:book_store/utils/constants/colors.dart';
import 'package:http/http.dart' as http;
// import 'package:get/get.dart';

import '../../../../shop/controller/NetworkHelper.dart';
import '/utils/constants/sizes.dart';
import '/utils/constants/text.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
// import 'package:flutter_regex/flutter_regex.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> with SingleTickerProviderStateMixin {
  // controllers
  final TextEditingController _firstCtrl = TextEditingController();
  final TextEditingController _lastCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  bool _obstext = true;
  String gender = '';
  List<String> genders = ["Male", "Female"];
  bool _agree = false;
  bool _isSubmitting = false;

  final _key = GlobalKey<FormState>();

  late final AnimationController _animController;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  var msg;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<http.Response> _addUser() async {
    setState(() => _isSubmitting = true);

    final http.Response response = await Network().postData({
      'first_name': _firstCtrl.text.trim(),
      'last_name': _lastCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'gender': gender,
      'password': _passwordCtrl.text,
    }, '/addUser.php');

    try {
      final res = jsonDecode(response.body);
      final serverMsg = res['msg'] ?? 'Account created';
      setState(() => msg = serverMsg);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(serverMsg), behavior: SnackBarBehavior.floating));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create account'), behavior: SnackBarBehavior.floating));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
    return response;
  }

  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter name';
    if (!RegExp(r'^[a-zA-Z]{2,}').hasMatch(v.trim())) return 'Must be valid letters (min 2)';
    return null;
  }

  String? _validateAddress(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter address';
    if (!RegExp(r"^[A-Za-z0-9'\.\-\s\,]{8,}").hasMatch(v.trim())) return 'Address seems short';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Please enter password';
    if (!RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$').hasMatch(v)) {
      return "Password must contain upper, lower, number and special char (min 8)";
    }
    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter email';
    if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$').hasMatch(v.trim())) return 'Enter a valid email';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Form(
          key: _key,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: TextFormField(
                    controller: _firstCtrl,
                    onChanged: (_) => setState(() {}),
                    validator: _validateName,
                    decoration: const InputDecoration(
                      labelText: TText.firstName,
                      prefixIcon: Icon(Iconsax.user),
                    ),
                  )),
                  const SizedBox(width: TSizes.spaceBtwInputFields),
                  Expanded(
                      child: TextFormField(
                    controller: _lastCtrl,
                    onChanged: (_) => setState(() {}),
                    validator: _validateName,
                    decoration: const InputDecoration(
                      labelText: TText.lastName,
                      prefixIcon: Icon(Iconsax.user),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
                decoration: const InputDecoration(
                  labelText: TText.email,
                  prefixIcon: Icon(Iconsax.direct),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              TextFormField(
                controller: _addressCtrl,
                validator: _validateAddress,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Iconsax.note_favorite),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: TText.phoneNumber,
                  prefixIcon: Icon(Iconsax.call),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              DropdownButtonFormField<String>(
                value: gender.isEmpty ? null : gender,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please select gender';
                  return null;
                },
                hint: const Text('Select Gender'),
                items: genders.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    gender = val ?? '';
                  });
                },
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              TextFormField(
                controller: _passwordCtrl,
                validator: _validatePassword,
                obscureText: _obstext,
                decoration: InputDecoration(
                  labelText: TText.password,
                  prefixIcon: const Icon(Iconsax.password_check),
                  suffixIcon: IconButton(
                    icon: _obstext ? const Icon(Iconsax.eye_slash) : const Icon(Iconsax.eye),
                    onPressed: () => setState(() => _obstext = !_obstext),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spcBtwItems),
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _agree,
                      onChanged: (value) => setState(() => _agree = value ?? false),
                    ),
                  ),
                  const SizedBox(width: TSizes.spcBtwItems),
                  Expanded(
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: TText.isAgree, style: Theme.of(context).textTheme.bodySmall),
                      TextSpan(
                          text: ' ${TText.privacyPolicy} ',
                          style: Theme.of(context).textTheme.bodyMedium!.apply(
                              color: TColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: TColors.primary)),
                      TextSpan(text: TText.and, style: Theme.of(context).textTheme.bodySmall),
                      TextSpan(
                          text: ' ${TText.termsOfUse} ',
                          style: Theme.of(context).textTheme.bodyMedium!.apply(
                              color: TColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: TColors.primary)),
                    ])),
                  ),
                ],
              ),
              const SizedBox(height: TSizes.spcBtwItems),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            if (!_agree) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                  content: Text('Please accept terms & privacy'), behavior: SnackBarBehavior.floating));
                              return;
                            }
                            if (_key.currentState!.validate()) {
                              await _addUser();
                              // navigate to login after success - keep your original flow
                              final route = MaterialPageRoute(builder: (context) => const LoginScreen());
                              Navigator.push(context, route);
                            }
                          },
                    child: _isSubmitting
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text(TText.createAccount)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
