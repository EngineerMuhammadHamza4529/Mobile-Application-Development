import 'dart:convert';

// import 'package:book_store/admin/category/category.dart';
import 'package:book_store/feature/authentication/screens.onboarding/login/login.dart';
import 'package:book_store/admin/admin.dart';
import 'package:book_store/feature/shop/controller/NetworkHelper.dart';
import 'package:book_store/feature/shop/screens/addToCart/addto_cart.dart';
import 'package:book_store/feature/shop/screens/profile/profile.dart';
import 'package:book_store/feature/shop/screens/setting/setting.dart';
import 'package:book_store/utils/constants/colors.dart';
// import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
// import 'package:http/http.dart';
import 'package:iconsax/iconsax.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.showleading = false,
    this.leadingIcon,
    this.leadingOnPressed,
    this.actions,
    this.showDefaultLeading = false,
    this.isLogedIn = false,
    this.isAdmin = false,
    this.id = '',
    this.showCartIcon = true,
  });

  final Widget? title;
  final List<Widget>? actions;
  final bool showleading;
  final Widget? leadingIcon;
  final VoidCallback? leadingOnPressed;
  final bool showDefaultLeading;
  final bool isLogedIn;
  final bool isAdmin;
  final String id;
  final bool showCartIcon;

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);
}

class _CustomAppBarState extends State<CustomAppBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title ?? const SizedBox.shrink();

    return SizeTransition(
      sizeFactor: _fade,
      axisAlignment: -1,
      child: AppBar(
        automaticallyImplyLeading: widget.showDefaultLeading,
        elevation: 0,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        leading: widget.showleading
            ? IconButton(onPressed: () => Get.back(), icon: const Icon(Iconsax.arrow_left))
            : widget.leadingIcon != null
                ? IconButton(onPressed: widget.leadingOnPressed, icon: widget.leadingIcon!)
                : null,
        title: FadeTransition(opacity: _fade, child: title),
        actions: [
          if (widget.showCartIcon)
            Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: Row(
                children: [
                  CustomCartWidget(
                    id: widget.id,
                    onPressed: () {
                      final route = MaterialPageRoute(builder: (context) => CartScreen(id: widget.id));
                      Navigator.push(context, route);
                    },
                  ),
                  const SizedBox(width: 6),
                  PopupMenuButton<int>(
                    icon: const Icon(Iconsax.more),
                    itemBuilder: (context) => [
                      PopupMenuItem<int>(
                        value: 0,
                        child: Row(children: [const Icon(Iconsax.user), const SizedBox(width: 10), Text('Profile', style: Theme.of(context).textTheme.titleMedium)]),
                      ),
                      PopupMenuItem<int>(
                        value: 1,
                        child: Row(children: [const Icon(Iconsax.setting), const SizedBox(width: 10), Text('Setting', style: Theme.of(context).textTheme.titleMedium)]),
                      ),
                      PopupMenuItem<int>(
                        value: 2,
                        child: Row(children: [const Icon(Iconsax.logout), const SizedBox(width: 10), Text(widget.isLogedIn ? 'Logout' : 'Login', style: Theme.of(context).textTheme.titleMedium)]),
                      ),
                      PopupMenuItem<int>(
                        value: 3,
                        enabled: widget.isAdmin,
                        child: Row(children: [const Icon(Iconsax.user), const SizedBox(width: 10), Text('AdminPanel', style: Theme.of(context).textTheme.titleMedium)]),
                      ),
                    ],
                    onSelected: (v) async {
                      if (v == 0) {
                        final route = MaterialPageRoute(builder: (context) => ProfileScreen(id: widget.id));
                        Navigator.push(context, route);
                      } else if (v == 1) {
                        final route = MaterialPageRoute(builder: (context) => SettingScreen(id: widget.id));
                        Navigator.push(context, route);
                      } else if (v == 2) {
                        final route = MaterialPageRoute(builder: (context) => const LoginScreen());
                        Navigator.push(context, route);
                      } else if (v == 3 && widget.isAdmin) {
                        final route = MaterialPageRoute(builder: (context) => const AdminScreen());
                        Navigator.push(context, route);
                      }
                    },
                  ),
                ],
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class CustomCartWidget extends StatefulWidget {
  const CustomCartWidget({super.key, this.onPressed, this.id = ''});
  final VoidCallback? onPressed;
  final String id;

  @override
  State<CustomCartWidget> createState() => _CustomCartWidgetState();
}

class _CustomCartWidgetState extends State<CustomCartWidget> with SingleTickerProviderStateMixin {
  List books = [];
  int total = 0;
  bool _loading = true;

  late AnimationController _badgeController;

  Future<http.Response> _getTotalCardNumber() async {
    final http.Response response = await Network().postData({"id": widget.id}, '/getTotalCartItem.php');

    try {
      final res = jsonDecode(response.body);
      final items = (res['items'] as List<dynamic>?) ?? [];
      if (items.isNotEmpty) {
        // try parse a number from first item
        final dyn = items[0];
        final val = dyn is Map && dyn.containsKey('totalNumber') ? dyn['totalNumber'] : null;
        final parsed = int.tryParse(val?.toString() ?? '') ?? 0;
        setState(() {
          books = items;
          total = parsed;
        });
      } else {
        setState(() {
          books = [];
          total = 0;
        });
      }
    } catch (_) {
      setState(() {
        books = [];
        total = 0;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
      // pulse badge when count > 0
      if (total > 0) _badgeController.forward(from: 0.0);
    }

    return response;
  }

  @override
  void initState() {
    super.initState();
    _badgeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _getTotalCardNumber();
  }

  @override
  void dispose() {
    _badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: widget.onPressed,
          icon: const Icon(Iconsax.shopping_bag, color: TColors.darkerGrey),
        ),
        if (!_loading && total > 0)
          Positioned(
            right: 4,
            top: 6,
            child: ScaleTransition(
              scale: CurvedAnimation(parent: _badgeController, curve: Curves.elasticOut),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6)]),
                child: Text(
                  total.toString(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          )
      ],
    );
  }
}
