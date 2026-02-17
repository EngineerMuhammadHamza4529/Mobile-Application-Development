import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';
import 'package:book_store/utils/constants/sizes.dart';

class AddAuthorsPage extends StatefulWidget {
  const AddAuthorsPage({super.key});

  @override
  State<AddAuthorsPage> createState() => _AddAuthorsPageState();
}

class _AddAuthorsPageState extends State<AddAuthorsPage>
    with SingleTickerProviderStateMixin {
  List categories = [];
  String _selectedCategory = '';
  List authors = [];
  String authName = '';
  String authBio = '';
  String catImage = '';
  String msg = '';

  bool _isLoading = false;
  bool _isSubmitting = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _getCategories();
    // start entrance animation after a short delay for nicer effect
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<http.Response> _getCategories() async {
    setState(() {
      _isLoading = true;
    });

    final http.Response response =
        await Network().postData({"O": "0", "S": "40"}, '/getCategories.php');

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
        _isLoading = false;
        msg = 'Failed to load categories';
      });
    }

    return response;
  }

  Future<http.Response> _addAuthors() async {
    setState(() {
      _isSubmitting = true;
    });

    final http.Response response = await Network().postData({
      'name': authName,
      'bio': authBio,
      'category': _selectedCategory,
    }, '/addAuthors.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        msg = res['msg'] ?? 'Unknown response';
        _isSubmitting = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Failed to add author';
        _isSubmitting = false;
      });
    }

    return response;
  }

  void _showConfirmationDialog() {
    showGeneralDialog(
      context: context,
      pageBuilder: (context, a1, a2) => const SizedBox.shrink(),
      barrierDismissible: true,
      barrierLabel: 'Confirm',
      transitionBuilder: (context, a1, a2, widget) {
        final curved = Curves.easeOutBack.transform(a1.value);
        return Transform.scale(
          scale: curved,
          child: Opacity(
            opacity: a1.value,
            child: AlertDialog(
              backgroundColor: Colors.white,
              title: const Text(
                'Confirm',
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              content: const Text(
                'Do you want to add this author?',
                style: TextStyle(
                    color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _addAuthors();

                    // show a small success snackbar and reset form
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg.isEmpty ? 'Author added' : msg),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );

                      // simple form reset and light animation
                      _formKey.currentState?.reset();
                      setState(() {
                        authName = '';
                        authBio = '';
                        if (categories.isNotEmpty) {
                          _selectedCategory = categories[0]['name'];
                        }
                      });

                      _animController.reverse().then((value) {
                        _animController.forward();
                      });
                    }
                  },
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add'),
                ),
              ],
            ),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Author',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // name
                  TextFormField(
                    key: const ValueKey('authorName'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Author name is required';
                      }
                      return null;
                    },
                    onChanged: (value) => authName = value,
                    decoration: InputDecoration(
                      labelText: 'Author Name',
                      prefixIcon: const Icon(Iconsax.user),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // bio
                  TextFormField(
                    key: const ValueKey('authorBio'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Author bio is required';
                      } else if (value.trim().length < 30) {
                        return 'Author bio must be at least 30 characters';
                      }
                      return null;
                    },
                    minLines: 3,
                    maxLines: 5,
                    onChanged: (value) => authBio = value,
                    decoration: InputDecoration(
                      labelText: 'Author Bio',
                      alignLabelWithHint: true,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 12.0, right: 8.0),
                        child: Icon(Iconsax.book),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwInputFields),

                  // category dropdown with animated container to highlight selection
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory.isEmpty ? null : _selectedCategory,
                      items: categories.map<DropdownMenuItem<String>>((elem) {
                        return DropdownMenuItem<String>(
                          value: elem['name'],
                          child: Text(elem['name']),
                        );
                      }).toList(),
                      validator: (value) {
                        if (value == null || value.isEmpty || value == 'Select Category') {
                          return 'Please select a book category';
                        }
                        return null;
                      },
                      hint: Text('Select category', style: Theme.of(context).textTheme.titleMedium),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: TSizes.spaceBtwSections),

                  // submit button with animated width change when loading
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  _showConfirmationDialog();
                                }
                              },
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Add Author'),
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
      appBar: AppBar(
        elevation: 0,
        title: const Text('Authors'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: TSizes.defultSpace, horizontal: TSizes.defultSpace),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // animated message area
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                        child: msg.isNotEmpty
                            ? Container(
                                key: ValueKey(msg),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Iconsax.tick_circle, size: 22),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(msg)),
                                    IconButton(
                                        onPressed: () {
                                          setState(() {
                                            msg = '';
                                          });
                                        },
                                        icon: const Icon(Icons.close))
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: TSizes.spaceBtwSections),

                      // nicely spaced form card
                      _buildFormCard(context),

                      const SizedBox(height: 24),

                      // small helper / tip with subtle entrance
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tip: Keep author bio concise (30+ characters) and choose correct category.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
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
