import 'dart:convert';

import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class AddCustomersPage extends StatefulWidget {
  const AddCustomersPage({super.key});

  @override
  State<AddCustomersPage> createState() => _AddCustomersPageState();
}

class _AddCustomersPageState extends State<AddCustomersPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _bioCtrl = TextEditingController();
  String _selectedCategory = '';

  bool _isSubmitting = false;
  bool _isLoading = false;
  String msg = '';

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<http.Response> _addCustomer() async {
    setState(() => _isSubmitting = true);

    final http.Response response = await Network().postData({
      'name': _nameCtrl.text.trim(),
      'bio': _bioCtrl.text.trim(),
      'category': _selectedCategory,
    }, '/AddCustomers.php');

    try {
      final res = jsonDecode(response.body);
      final serverMsg = res['msg'] ?? 'Customer added';
      setState(() {
        msg = serverMsg;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
        // reset form
        _formKey.currentState?.reset();
        _nameCtrl.clear();
        _bioCtrl.clear();
        _selectedCategory = '';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add customer'), behavior: SnackBarBehavior.floating));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    return response;
  }

  void _showConfirmationDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'confirm',
      pageBuilder: (context, a1, a2) => const SizedBox.shrink(),
      transitionBuilder: (context, a1, a2, widget) {
        final scale = Curves.easeOutBack.transform(a1.value);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: a1.value,
            child: AlertDialog(
              title: const Text('Confirm'),
              content: const Text('Do you want to add this customer?'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await _addCustomer();
                        },
                  child: _isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Add'),
                ),
              ],
            ),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 340),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, title: const Text('Add Customer')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Add Customer', style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: TSizes.spaceBtwInputFields),

                        TextFormField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(labelText: 'Customer Name', prefixIcon: const Icon(Iconsax.user), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Name is required';
                            if (v.trim().length < 2) return 'At least 2 characters';
                            return null;
                          },
                        ),

                        const SizedBox(height: TSizes.spaceBtwInputFields),

                        TextFormField(
                          controller: _bioCtrl,
                          minLines: 3,
                          maxLines: 5,
                          decoration: InputDecoration(labelText: 'Customer Notes / Bio', prefixIcon: const Icon(Iconsax.note), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Notes required';
                            if (v.trim().length < 10) return 'At least 10 characters';
                            return null;
                          },
                        ),

                        const SizedBox(height: TSizes.spaceBtwInputFields),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory.isEmpty ? null : _selectedCategory,
                            items: const [
                              DropdownMenuItem(value: 'regular', child: Text('Regular')),
                              DropdownMenuItem(value: 'vip', child: Text('VIP')),
                              DropdownMenuItem(value: 'wholesale', child: Text('Wholesale')),
                            ],
                            onChanged: (v) => setState(() => _selectedCategory = v ?? ''),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please select customer type';
                              return null;
                            },
                            hint: Text('Customer Type', style: Theme.of(context).textTheme.titleMedium),
                          ),
                        ),

                        const SizedBox(height: TSizes.spaceBtwSections),

                        SizedBox(
                          width: double.infinity,
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 250),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                              onPressed: _isSubmitting
                                  ? null
                                  : () {
                                      if (_formKey.currentState!.validate()) _showConfirmationDialog();
                                    },
                              child: _isSubmitting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Add Customer'),
                            ),
                          ),
                        ),

                        const SizedBox(height: TSizes.spaceBtwInputFields),

                        if (msg.isNotEmpty)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              children: [
                                const Icon(Iconsax.tick_circle, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(msg)),
                                IconButton(onPressed: () => setState(() => msg = ''), icon: const Icon(Icons.close))
                              ],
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
