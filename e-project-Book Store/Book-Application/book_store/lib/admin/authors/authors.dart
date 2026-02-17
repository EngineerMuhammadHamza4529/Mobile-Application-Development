import 'dart:convert';

import 'package:book_store/admin/admin.dart';
import 'package:book_store/admin/authors/add_authors.dart';
import 'package:book_store/common/widgets/products/custom_search.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class AuthorsPage extends StatefulWidget {
  const AuthorsPage({super.key});

  @override
  State<AuthorsPage> createState() => _AuthorsPageState();
}

class _AuthorsPageState extends State<AuthorsPage>
    with SingleTickerProviderStateMixin {
  List authors = [];
  String msg = '';
  bool _isLoading = false;
  bool _isDeleting = false;

  // small entrance animation for the list
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _getAuthors();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<http.Response> _getAuthors() async {
    setState(() {
      _isLoading = true;
    });

    final http.Response response =
        await Network().postData({'name': ''}, '/getAuthors.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        authors = res['authors'] ?? [];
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

  Future<http.Response> _getAuthorsByName(String name) async {
    setState(() {
      _isLoading = true;
    });

    final http.Response response =
        await Network().postData({'name': name}, '/getAuthorByName.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        authors = res['authors'] ?? [];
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

  Future<http.Response> _deleteAuthor(String id) async {
    setState(() {
      _isDeleting = true;
    });

    final http.Response response =
        await Network().postData({'id': id}, '/deleteAuthors.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        msg = res['msg'] ?? 'Deleted';
        // remove locally for instant feedback
        authors.removeWhere((a) => a['id'] == id);
        _isDeleting = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Delete failed';
        _isDeleting = false;
      });
    }

    // show a little SnackBar for user
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    return response;
  }

  void _showDeleteConfirmation(String id) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Delete',
      pageBuilder: (context, a1, a2) => const SizedBox.shrink(),
      transitionBuilder: (context, a1, a2, widget) {
        final curved = Curves.easeOutBack.transform(a1.value);
        return Transform.scale(
          scale: curved,
          child: Opacity(
            opacity: a1.value,
            child: AlertDialog(
              title: const Text('Confirm Delete'),
              content: const Text('Do you really want to delete this author?'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await _deleteAuthor(id);
                  },
                  child: _isDeleting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Delete'),
                ),
              ],
            ),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  Future<void> _refresh() async {
    await _getAuthors();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SearchWidget(
          onPressedFn: () {},
          onChanged: (value) {
            _getAuthorsByName(value);
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
            child: ElevatedButton.icon(
              icon: const Icon(Iconsax.add),
              label: const Text('Add'),
              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () async {
                final route = MaterialPageRoute(builder: (context) => const AddAuthorsPage());
                await Navigator.push(context, route);
                // after returning, refresh list
                _getAuthors();
              },
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: Column(
            children: [
              // animated status message
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: msg.isNotEmpty
                    ? Container(
                        key: ValueKey(msg),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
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

              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: authors.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 60),
                                  Center(
                                    child: Column(
                                      children: [
                                        const Icon(Iconsax.user_tag, size: 64),
                                        const SizedBox(height: 12),
                                        Text('No authors found', style: Theme.of(context).textTheme.titleMedium),
                                      ],
                                    ),
                                  )
                                ],
                              )
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                itemCount: authors.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final author = authors[index];

                                  return Dismissible(
                                    key: ValueKey(author['id']),
                                    direction: DismissDirection.endToStart,
                                    confirmDismiss: (direction) async {
                                      // show our custom confirmation
                                      _showDeleteConfirmation(author['id']);
                                      // return false here because we handle deletion after confirmation
                                      return false;
                                    },
                                    background: Container(
                                      padding: const EdgeInsets.only(right: 20),
                                      alignment: Alignment.centerRight,
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.delete, color: Colors.white),
                                    ),
                                    child: FadeTransition(
                                      opacity: _fadeAnim,
                                      child: AdminPanelCard(
                                        showActions: true,
                                        deleteOnPress: () => _showDeleteConfirmation(author['id']),
                                        updateOnPress: () {
                                          // TODO: open update author page (not in scope) - could push to edit screen
                                        },
                                        applyMargin: false,
                                        title: author['author_name'] ?? 'Unknown',
                                        subTitle: (author['bio'] ?? '').toString().length > 60
                                            ? (author['bio'] ?? '').toString().substring(0, 60) + '...'
                                            : (author['bio'] ?? ''),
                                        icon: const Icon(Iconsax.user),
                                        onTap: () {
                                          // optional: show author details
                                        },
                                      ),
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
