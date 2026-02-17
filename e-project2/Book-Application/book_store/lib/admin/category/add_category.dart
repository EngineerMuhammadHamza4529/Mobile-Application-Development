import 'dart:convert';

import 'package:book_store/admin/category/category.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class AddCategoryPage extends StatefulWidget {
  const AddCategoryPage({super.key});

  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends State<AddCategoryPage>
    with SingleTickerProviderStateMixin {
  List categories = [];
  String msg = '';

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _loadInitial();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _animController.forward();
    });
  }

  Future<void> _loadInitial() async {
    await _getCategories();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<http.Response> _getCategories() async {
    setState(() => _isLoading = true);
    final http.Response response = await Network().postData({"O": "0", "S": "15"}, '/getCategories.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        categories = res['categories'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Failed to load categories';
        _isLoading = false;
      });
    }

    return response;
  }

  Future<http.Response> _addCategory() async {
    setState(() => _isSubmitting = true);
    final http.Response response = await Network().postData({
      'name': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
    }, '/addCategory.php');

    try {
      var res = jsonDecode(response.body);
      final serverMsg = res['msg'] ?? 'Category added';
      setState(() {
        msg = serverMsg;
        _isSubmitting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
        // clear form
        _formKey.currentState?.reset();
        _nameCtrl.clear();
        _descCtrl.clear();
        // refresh categories list
        await _getCategories();
      }
    } catch (e) {
      setState(() {
        msg = 'Add category failed';
        _isSubmitting = false;
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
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
              content: const Text('Click OK to add this category.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          Navigator.pop(context);
                          await _addCategory();
                          // navigate back to categories page if desired
                          if (mounted) {
                            final route = MaterialPageRoute(builder: (context) => const CategoriesPage());
                            Navigator.pushReplacement(context, route);
                          }
                        },
                  child: _isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context) {
    return SlideTransition(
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
                  Text('Add Category', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Category name',
                      prefixIcon: const Icon(Iconsax.book),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Category name is required';
                      return null;
                    },
                  ),

                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  TextFormField(
                    controller: _descCtrl,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      prefixIcon: const Icon(Iconsax.bookmark),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Description is required';
                      if (value.trim().length < 5) return 'At least 5 characters';
                      return null;
                    },
                  ),

                  const SizedBox(height: TSizes.spaceBtwSections),

                  SizedBox(
                    width: double.infinity,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  _showConfirmationDialog();
                                }
                              },
                        child: _isSubmitting
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Add Category'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, title: const Text('Add Category')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: msg.isNotEmpty
                            ? Container(
                                key: ValueKey(msg),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
                                child: Row(children: [
                                  const Icon(Iconsax.tick_circle, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(msg)),
                                  IconButton(onPressed: () => setState(() => msg = ''), icon: const Icon(Icons.close))
                                ]),
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: TSizes.spaceBtwSections),

                      _buildForm(context),

                      const SizedBox(height: 16),

                      FadeTransition(
                        opacity: _fadeAnim,
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, size: 16),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Tip: Keep category names short and descriptive.', style: Theme.of(context).textTheme.bodySmall))
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
