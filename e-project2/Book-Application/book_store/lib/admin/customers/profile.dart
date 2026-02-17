import 'dart:convert';

import 'package:book_store/feature/shop/controller/NetworkHelper.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.id = ''});

  final String id;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // controllers for readonly fields (safer than initialValue indexing)
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<http.Response> _getUser() async {
    setState(() => _isLoading = true);

    final http.Response response =
        await Network().postData({'id': widget.id}, '/getCustomerById.php');

    try {
      final res = jsonDecode(response.body);
      final List<dynamic> custList = (res['customer'] as List<dynamic>?) ?? [];

      if (custList.isNotEmpty) {
        final Map<String, dynamic> cust = Map<String, dynamic>.from(custList[0]);

        // fill controllers safely
        _nameCtrl.text = (cust['Name'] ?? '').toString();
        _emailCtrl.text = (cust['Email'] ?? '').toString();
        _passwordCtrl.text = (cust['password'] ?? '').toString();
        _phoneCtrl.text = (cust['Phone'] ?? '').toString();
        _addressCtrl.text = (cust['Address'] ?? '').toString();
      } else {
        // clear if nothing returned
        _nameCtrl.clear();
        _emailCtrl.clear();
        _passwordCtrl.clear();
        _phoneCtrl.clear();
        _addressCtrl.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('User not found'),
            behavior: SnackBarBehavior.floating,
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to load user'),
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    return response;
  }

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Widget _infoField(String label, TextEditingController controller, {bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: TSizes.spaceBtwInputFields),
        TextFormField(
          controller: controller,
          enabled: false,
          obscureText: obscure && _obscurePassword,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            suffixIcon: obscure
                ? IconButton(
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, title: const Text('Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              // avatar + name/email row
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: SizedBox(
                                      width: 96,
                                      height: 96,
                                      child: Image.asset(
                                        'assets/images/Users/male.jpg',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'Unknown',
                                            style: Theme.of(context).textTheme.headlineSmall),
                                        const SizedBox(height: 6),
                                        Text(_emailCtrl.text.isNotEmpty ? _emailCtrl.text : '-', style: Theme.of(context).textTheme.bodyMedium),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: TSizes.spaceBtwSections),

                              // details card
                              Card(
                                color: Colors.grey.shade50,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    children: [
                                      _infoField('User Name', _nameCtrl),
                                      const SizedBox(height: TSizes.spaceBtwInputFields),
                                      _infoField('Email', _emailCtrl),
                                      const SizedBox(height: TSizes.spaceBtwInputFields),
                                      _infoField('Password', _passwordCtrl, obscure: true),
                                      const SizedBox(height: TSizes.spaceBtwInputFields),
                                      _infoField('Phone', _phoneCtrl),
                                      const SizedBox(height: TSizes.spaceBtwInputFields),
                                      _infoField('Address', _addressCtrl),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: TSizes.spaceBtwSections),

                              // actions
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        // navigate to update screen (keep existing import)
                                        Navigator.pushNamed(context, '/updateCustomer', arguments: widget.id);
                                      },
                                      child: const Text('Edit'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        // copy email logic omitted (no new imports) —
                                        // show a toast-like feedback with SnackBar instead
                                        final email = _emailCtrl.text;
                                        if (email.isNotEmpty) {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                            content: Text('Email available (copy manually)'),
                                            behavior: SnackBarBehavior.floating,
                                          ));
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                            content: Text('No email to copy'),
                                            behavior: SnackBarBehavior.floating,
                                          ));
                                        }
                                      },
                                      child: const Text('Contact'),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: [
                          const Icon(Icons.info_outline, size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Tip: Use Edit to update customer details.', style: Theme.of(context).textTheme.bodySmall))
                        ],
                      )
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
