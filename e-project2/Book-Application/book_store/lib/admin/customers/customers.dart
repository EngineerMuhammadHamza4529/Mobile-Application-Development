import 'dart:convert';

import 'package:book_store/admin/admin.dart';
import 'package:book_store/admin/customers/profile.dart';
import 'package:book_store/admin/customers/update_customer.dart';
import 'package:book_store/common/widgets/products/custom_search.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../feature/shop/controller/NetworkHelper.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage>
    with SingleTickerProviderStateMixin {
  List customers = [];
  String msg = '';
  bool _isLoading = false;
  bool _isDeleting = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _getCustomers();
    Future.delayed(const Duration(milliseconds: 200), () => _controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<http.Response> _getCustomers() async {
    setState(() => _isLoading = true);
    final http.Response response =
        await Network().postData({'O': '0', 'S': '1000'}, '/getCustomers.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        customers = res['customers'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        msg = 'Failed to load customers';
        _isLoading = false;
      });
    }

    return response;
  }

  Future<http.Response> _getCustomersByName(String name) async {
    setState(() => _isLoading = true);
    final http.Response response = await Network().postData({'name': name}, '/getCustomersByName.php');

    try {
      var res = jsonDecode(response.body);
      setState(() {
        customers = res['customers'] ?? [];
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

  Future<http.Response> _deleteCustomer(String id) async {
    setState(() => _isDeleting = true);
    final http.Response response = await Network().postData({'id': id}, '/deleteCustomers.php');

    try {
      var res = jsonDecode(response.body);
      final serverMsg = res['msg'] ?? 'Deleted';
      setState(() {
        msg = serverMsg;
        customers.removeWhere((c) => c['CustomerID'] == id);
        _isDeleting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
      }
    } catch (e) {
      setState(() {
        msg = 'Delete failed';
        _isDeleting = false;
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
    }

    return response;
  }

  void _showDeleteConfirmation(String id) {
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
              title: const Text('Delete customer'),
              content: const Text('Do you really want to delete this customer?'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: _isDeleting
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await _deleteCustomer(id);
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

  Future<void> _refresh() async {
    await _getCustomers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: Column(
            children: [
              SearchWidget(onPressedFn: () {}, onChanged: (value) => _getCustomersByName(value)),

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
                        child: customers.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 120),
                                  Center(child: Column(children: [const Icon(Iconsax.user_tag, size: 64), const SizedBox(height: 12), Text('No customers found', style: Theme.of(context).textTheme.titleMedium)])),
                                ],
                              )
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                itemCount: customers.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final customer = customers[index];
                                  return Dismissible(
                                    key: ValueKey(customer['CustomerID']),
                                    direction: DismissDirection.endToStart,
                                    confirmDismiss: (direction) async {
                                      _showDeleteConfirmation(customer['CustomerID']);
                                      return false;
                                    },
                                    background: Container(
                                      padding: const EdgeInsets.only(right: 20),
                                      alignment: Alignment.centerRight,
                                      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
                                      child: const Icon(Icons.delete, color: Colors.white),
                                    ),
                                    child: FadeTransition(
                                      opacity: _fadeAnim,
                                      child: AdminPanelCard(
                                        showActions: true,
                                        deleteOnPress: () => _showDeleteConfirmation(customer['CustomerID']),
                                        updateOnPress: () {
                                          final route = MaterialPageRoute(builder: (context) => UpdateCustomerScreen(id: customer['CustomerID']));
                                          Navigator.push(context, route);
                                        },
                                        applyMargin: false,
                                        title: customer['Name'] ?? 'No name',
                                        subTitle: customer['Email'] ?? '',
                                        icon: const Icon(Iconsax.user),
                                        onTap: () {
                                          final route = MaterialPageRoute(builder: (context) => ProfileScreen(id: customer['CustomerID']));
                                          Navigator.push(context, route);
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
