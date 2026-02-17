import 'dart:convert';

import 'package:book_store/admin/books/add_book.dart';
import 'package:book_store/admin/books/update_book.dart';
import 'package:book_store/common/widgets/products/custom_heading.dart';
import 'package:book_store/common/widgets/products/custom_search.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> with SingleTickerProviderStateMixin {
  List books = [];
  bool _isLoading = false;
  String msg = '';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _getBooksByCat();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<http.Response> _getBooksByCat() async {
    setState(() => _isLoading = true);
    final http.Response response = await Network().postData({"name": '', "O": '0', "S": '16'}, '/getBookByCat.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        books = res['books'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Failed to load books';
        _isLoading = false;
      });
    }

    return response;
  }

  Future<http.Response> _getBooksBySearch(String bookName) async {
    setState(() => _isLoading = true);
    final http.Response response = await Network().postData({"name": bookName, 'O': '0', 'S': '15'}, '/getBookByName.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        books = res['books'] ?? [];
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

  void _showInfoDialog(String title, String content) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'info',
      pageBuilder: (context, a1, a2) => const SizedBox.shrink(),
      transitionBuilder: (context, a1, a2, widget) {
        final scale = Curves.easeOutBack.transform(a1.value);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: a1.value,
            child: AlertDialog(
              title: Text(title),
              content: Text(content),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _refresh() async {
    await _getBooksByCat();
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
              SearchWidget(onPressedFn: () {}, onChanged: (value) => _getBooksBySearch(value)),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              CustomHeadingWidget(
                btnOnPressed: () async {
                  final route = MaterialPageRoute(builder: (context) => const AddBookPage());
                  await Navigator.push(context, route);
                  // refresh after returning
                  _getBooksByCat();
                },
                btnText: 'Add book',
                title: 'Books',
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              // status message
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
                        child: books.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 120),
                                  Center(
                                    child: Column(children: [
                                      const Icon(Iconsax.book, size: 64),
                                      const SizedBox(height: 12),
                                      Text('No books found', style: Theme.of(context).textTheme.titleMedium),
                                    ]),
                                  )
                                ],
                              )
                            : GridView.builder(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 12),
                                itemCount: books.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  mainAxisExtent: 320,
                                ),
                                itemBuilder: (context, index) {
                                  final book = books[index];
                                  // simple staggered appearance per item
                                  return TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.0, end: 1.0),
                                    duration: Duration(milliseconds: 350 + (index * 30)),
                                    curve: Curves.easeOut,
                                    builder: (context, value, child) {
                                      return Opacity(opacity: value, child: Transform.translate(offset: Offset(0, (1 - value) * 10), child: child));
                                    },
                                    child: AdminVerticalCard(
                                      book: book,
                                      onEdit: () async {
                                        final route = MaterialPageRoute(builder: (context) => UpdateBookPage(book: book));
                                        await Navigator.push(context, route);
                                        _getBooksByCat();
                                      },
                                      onDelete: () {
                                        // simple info for now - you can wire delete API here
                                        _showInfoDialog('Delete', 'Delete action not implemented yet.');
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

class AdminVerticalCard extends StatelessWidget {
  const AdminVerticalCard({super.key, required this.book, required this.onEdit, required this.onDelete});
  final Map<String, dynamic> book;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // image area with fixed height and clipped corners
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14)),
              child: Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: book['images'] != null && (book['images'] as String).isNotEmpty
                    ? Image.asset('assets/images/Products/${book['images']}', fit: BoxFit.cover)
                    : Center(child: Icon(Iconsax.book, size: 48, color: Colors.grey.shade400)),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book['Title'] ?? 'Untitled', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(book['name'] ?? '', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("${book['Price']}", style: Theme.of(context).textTheme.labelLarge),
                      Row(
                        children: [
                          IconButton(onPressed: onEdit, icon: const Icon(Iconsax.setting)),
                          IconButton(onPressed: onDelete, icon: const Icon(Iconsax.trash)),
                        ],
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
