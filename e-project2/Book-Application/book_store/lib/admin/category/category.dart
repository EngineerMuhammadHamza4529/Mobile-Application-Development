import 'dart:convert';

import 'package:book_store/admin/category/add_category.dart';
import 'package:book_store/admin/category/update_book.dart';
import 'package:book_store/common/widgets/products/custom_heading.dart';
import 'package:book_store/common/widgets/products/custom_search.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage>
    with SingleTickerProviderStateMixin {
  List categories = [];
  bool _isLoading = false;
  String msg = '';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _getAllCategories();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<http.Response> _getAllCategories() async {
    setState(() => _isLoading = true);
    final http.Response response =
        await Network().postData({"O": '0', "S": '16'}, '/getCategories.php');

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

  Future<http.Response> _getCategoriesBySearch(String catName) async {
    setState(() => _isLoading = true);
    final http.Response response =
        await Network().postData({"name": catName}, '/getCategoryByname.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        categories = res['categories'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Search failed';
        _isLoading = false;
      });
    }

    return response;
  }

  Future<void> _refresh() async {
    await _getAllCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchWidget(onPressedFn: () {}, onChanged: (value) => _getCategoriesBySearch(value)),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              CustomHeadingWidget(
                btnOnPressed: () async {
                  final route = MaterialPageRoute(builder: (context) => const AddCategoryPage());
                  await Navigator.push(context, route);
                  _getAllCategories();
                },
                btnText: 'Add Category',
                title: 'Categories',
              ),

              const SizedBox(height: TSizes.spaceBtwSections),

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

              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: categories.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 120),
                                  Center(child: Column(children: [const Icon(Iconsax.box, size: 64), const SizedBox(height: 12), Text('No categories found', style: Theme.of(context).textTheme.titleMedium)])),
                                ],
                              )
                            : GridView.builder(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 12),
                                itemCount: categories.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  mainAxisExtent: 320,
                                ),
                                itemBuilder: (context, index) {
                                  final cat = categories[index];
                                  return TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.0, end: 1.0),
                                    duration: Duration(milliseconds: 300 + (index * 25)),
                                    curve: Curves.easeOut,
                                    builder: (context, value, child) {
                                      return Opacity(opacity: value, child: Transform.translate(offset: Offset(0, (1 - value) * 10), child: child));
                                    },
                                    child: AdminVerticalCard(
                                      book: cat,
                                      onDeleted: (message) {
                                        setState(() {
                                          msg = message;
                                        });
                                        _getAllCategories();
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminVerticalCard extends StatefulWidget {
  const AdminVerticalCard({super.key, required this.book, required this.onDeleted});
  final Map<String, dynamic> book;
  final void Function(String message) onDeleted;

  @override
  State<AdminVerticalCard> createState() => _AdminVerticalCardState();
}

class _AdminVerticalCardState extends State<AdminVerticalCard> {
  bool _isDeleting = false;

  Future<http.Response> _deleteCategory() async {
    setState(() => _isDeleting = true);
    final http.Response response = await Network().postData({'id': '${widget.book['id']}'}, '/deleteCategory.php');

    try {
      var res = jsonDecode(response.body);
      final serverMsg = res['msg'] ?? 'Deleted';
      setState(() => _isDeleting = false);
      // notify parent
      widget.onDeleted(serverMsg);
    } catch (e) {
      setState(() => _isDeleting = false);
      widget.onDeleted('Delete failed');
    }

    return response;
  }

  void _showConfirmationDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'delete',
      pageBuilder: (context, a1, a2) => const SizedBox.shrink(),
      transitionBuilder: (context, a1, a2, widget) {
        final scale = Curves.easeOutBack.transform(a1.value);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: a1.value,
            child: AlertDialog(
              title: const Text('Confirm Delete'),
              content: const Text('Do you really want to delete this category?'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: _isDeleting
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await _deleteCategory();
                        },
                  child: _isDeleting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Delete'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14)),
            child: Container(
              height: 180,
              width: double.infinity,
              color: Colors.grey.shade200,
              child: widget.book['image'] != null && (widget.book['image'] as String).isNotEmpty
                  ? Image.asset('assets/images/${widget.book['image']}', fit: BoxFit.cover)
                  : Center(child: Icon(Iconsax.box, size: 48, color: Colors.grey.shade400)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.book['name'] ?? 'Untitled', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(widget.book['description'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox.shrink(),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            final route = MaterialPageRoute(builder: (context) => UpdateCategoryPage(book: widget.book));
                            Navigator.push(context, route);
                          },
                          icon: const Icon(Iconsax.setting),
                        ),
                        IconButton(onPressed: _showConfirmationDialog, icon: const Icon(Iconsax.trash)),
                      ],
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
