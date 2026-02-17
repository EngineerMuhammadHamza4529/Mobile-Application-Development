import 'dart:convert';

import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage>
    with SingleTickerProviderStateMixin {
  List categories = [];
  List authors = [];
  String _selectedCategory = "";
  String _selectedAuthor = "";

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  String msg = '';
  bool _isLoading = false;
  bool _isSubmitting = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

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
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<http.Response> _getCategories() async {
    setState(() => _isLoading = true);
    final http.Response response =
        await Network().postData({"O": "0", "S": "50"}, '/getCategories.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        categories = res['categories'] ?? [];
        if (categories.isNotEmpty) {
          _selectedCategory = categories[0]['name'];
        }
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

  Future<http.Response> _getAuthorsByCategory(String catName) async {
    setState(() => _isLoading = true);
    final http.Response response =
        await Network().postData({'name': catName}, '/getAuthorByCat.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        authors = res['authors'] ?? [];
        if (authors.isNotEmpty) _selectedAuthor = authors[0]['author_name'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Failed to load authors';
        _isLoading = false;
      });
    }

    return response;
  }

  Future<http.Response> _addBook() async {
    // parse numeric fields safely
    double price = 0;
    int qty = 0;
    try {
      price = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
      qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    } catch (_) {}

    setState(() => _isSubmitting = true);

    final http.Response response = await Network().postData({
      'Title': _nameCtrl.text.trim(),
      'Price': price.toString(),
      'StockQuantity': qty.toString(),
      'AuthorID': _selectedAuthor,
      'description': _descCtrl.text.trim(),
      'CategoryId': _selectedCategory,
    }, '/addProduct.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        msg = res['msg'] ?? 'Book added';
        _isSubmitting = false;
      });

      // show success and reset
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
        ));

        _formKey.currentState?.reset();
        _nameCtrl.clear();
        _priceCtrl.clear();
        _qtyCtrl.clear();
        _descCtrl.clear();
        if (categories.isNotEmpty) _selectedCategory = categories[0]['name'];
        if (authors.isNotEmpty) _selectedAuthor = authors[0]['author_name'];

        // small pop animation to indicate success
        _animController.reverse().then((_) => _animController.forward());
      }
    } catch (e) {
      setState(() {
        msg = 'Add book failed';
        _isSubmitting = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
        ));
      }
    }

    return response;
  }

  void _showConfirmDialog() {
    showGeneralDialog(
      context: context,
      barrierLabel: 'Confirm',
      barrierDismissible: true,
      pageBuilder: (context, a1, a2) => const SizedBox.shrink(),
      transitionBuilder: (context, a1, a2, widget) {
        final scale = Curves.easeOutBack.transform(a1.value);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: a1.value,
            child: AlertDialog(
              title: const Text('Confirm'),
              content: const Text('Do you want to add this book?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _addBook();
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
                  Text('Add Book', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // Book name
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Book name',
                      prefixIcon: const Icon(Iconsax.book),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Book name is required';
                      if (value.trim().length < 3) return 'At least 3 characters';
                      return null;
                    },
                  ),

                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // Price & Quantity row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Price',
                            prefixIcon: const Icon(Iconsax.wallet),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Price is required';
                            final p = double.tryParse(value.trim());
                            if (p == null || p <= 0) return 'Enter a valid price';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: TSizes.spaceBtwInputFields),
                      Expanded(
                        child: TextFormField(
                          controller: _qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Quantity',
                            prefixIcon: const Icon(Iconsax.cloud_plus),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Quantity is required';
                            final q = int.tryParse(value.trim());
                            if (q == null || q < 0) return 'Enter a valid quantity';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // Description
                  TextFormField(
                    controller: _descCtrl,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      prefixIcon: const Icon(Iconsax.document),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Description is required';
                      if (value.trim().length < 10) return 'At least 10 characters';
                      return null;
                    },
                  ),

                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // Category & Author dropdowns
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory.isEmpty ? null : _selectedCategory,
                            items: categories.map<DropdownMenuItem<String>>((elem) {
                              return DropdownMenuItem<String>(value: elem['name'], child: Text(elem['name']));
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategory = value ?? '';
                                _getAuthorsByCategory(_selectedCategory);
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Select category';
                              return null;
                            },
                            hint: Text('Category', style: Theme.of(context).textTheme.titleMedium),
                          ),
                        ),
                      ),
                      const SizedBox(width: TSizes.spaceBtwInputFields),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: _selectedAuthor.isEmpty ? null : _selectedAuthor,
                            items: authors.map<DropdownMenuItem<String>>((elem) {
                              return DropdownMenuItem<String>(
                                  value: elem['author_name'], child: Text(elem['author_name']));
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedAuthor = value ?? '';
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Select author';
                              return null;
                            },
                            hint: Text('Author', style: Theme.of(context).textTheme.titleMedium),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TSizes.spaceBtwSections),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  _showConfirmDialog();
                                }
                              },
                        child: _isSubmitting
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Add Book'),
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
      appBar: AppBar(elevation: 0, title: const Text('Add Book')),
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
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
                                decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  children: [
                                    const Icon(Iconsax.tick_circle, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(msg)),
                                    IconButton(onPressed: () => setState(() => msg = ''), icon: const Icon(Icons.close))
                                  ],
                                ),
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
                            Expanded(
                              child: Text('Tip: Use real prices (numbers) and choose a category first.',
                                  style: Theme.of(context).textTheme.bodySmall),
                            )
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
