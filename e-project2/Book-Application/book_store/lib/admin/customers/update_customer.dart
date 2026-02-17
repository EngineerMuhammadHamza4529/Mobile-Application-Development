import 'dart:convert';

import 'package:book_store/feature/shop/controller/NetworkHelper.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UpdateCustomerScreen extends StatefulWidget {
  const UpdateCustomerScreen({super.key, this.isLogedin = false, this.id = ''});

  final bool isLogedin;
  final String id;
  @override
  State<UpdateCustomerScreen> createState() => _UpdateCustomerScreenState();
}

class _UpdateCustomerScreenState extends State<UpdateCustomerScreen>
    with SingleTickerProviderStateMixin {
  // controllers instead of initialValue indexing to avoid range/null errors
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;

  bool _isLoading = false;
  bool _isSubmitting = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController();

    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _fetchUser();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<http.Response> _fetchUser() async {
    setState(() => _isLoading = true);

    final http.Response response = await Network().postData({'id': widget.id}, '/getCustomerById.php');

    try {
      final res = jsonDecode(response.body);
      final List<dynamic> cust = (res['customer'] as List<dynamic>?) ?? [];

      if (cust.isNotEmpty) {
        final Map<String, dynamic> u = Map<String, dynamic>.from(cust[0]);
        _nameCtrl.text = (u['Name'] ?? '').toString();
        _emailCtrl.text = (u['Email'] ?? '').toString();
        _passwordCtrl.text = (u['password'] ?? '').toString();
        _phoneCtrl.text = (u['Phone'] ?? '').toString();
        _addressCtrl.text = (u['Address'] ?? '').toString();
      } else {
        // nothing found — clear controllers
        _nameCtrl.clear();
        _emailCtrl.clear();
        _passwordCtrl.clear();
        _phoneCtrl.clear();
        _addressCtrl.clear();
      }
    } catch (e) {
      // ignore parse error but keep UI stable
      _nameCtrl.clear();
      _emailCtrl.clear();
      _passwordCtrl.clear();
      _phoneCtrl.clear();
      _addressCtrl.clear();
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

  Future<http.Response> _updateUser() async {
    setState(() => _isSubmitting = true);

    final http.Response response = await Network().postData({
      'id': widget.id,
      'Name': _nameCtrl.text.trim(),
      'Email': _emailCtrl.text.trim(),
      'password': _passwordCtrl.text.trim(),
      'Phone': _phoneCtrl.text.trim(),
      'Address': _addressCtrl.text.trim(),
    }, '/updateCustomer.php');

    try {
      final res = jsonDecode(response.body);
      final serverMsg = res['msg'] ?? 'Updated';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(serverMsg), behavior: SnackBarBehavior.floating));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update failed'), behavior: SnackBarBehavior.floating));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    return response;
  }

  Widget _buildField(String label, TextEditingController ctrl, {bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: TSizes.spaceBtwInputFields),
        TextFormField(
          controller: ctrl,
          obscureText: obscure,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return '$label is required';
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, title: const Text('Update Customer')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: SlideTransition(
                    position: _slideAnim,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // avatar + title
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(60),
                                      child: SizedBox(
                                        width: 96,
                                        height: 96,
                                        child: Image.asset('assets/images/Users/male.jpg', fit: BoxFit.cover),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Edit Customer', style: Theme.of(context).textTheme.headlineSmall),
                                          const SizedBox(height: 6),
                                          Text('Update customer details below', style: Theme.of(context).textTheme.bodySmall),
                                        ],
                                      ),
                                    )
                                  ],
                                ),

                                const SizedBox(height: TSizes.spaceBtwSections),

                                _buildField('User Name', _nameCtrl),
                                const SizedBox(height: TSizes.spaceBtwInputFields),
                                _buildField('Email', _emailCtrl),
                                const SizedBox(height: TSizes.spaceBtwInputFields),
                                _buildField('Password', _passwordCtrl, obscure: false),
                                const SizedBox(height: TSizes.spaceBtwInputFields),
                                _buildField('Phone', _phoneCtrl),
                                const SizedBox(height: TSizes.spaceBtwInputFields),
                                _buildField('Address', _addressCtrl),

                                const SizedBox(height: TSizes.spaceBtwSections),

                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _isSubmitting
                                            ? null
                                            : () {
                                                // reset to last fetched values
                                                _fetchUser();
                                              },
                                        child: const Text('Reset'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: _isSubmitting
                                            ? null
                                            : () async {
                                                if (_formKey.currentState!.validate()) {
                                                  await _updateUser();
                                                }
                                              },
                                        child: _isSubmitting
                                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Text('Save'),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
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
