// keep your existing imports
// import 'package:book_store/common/widgets/appbar/appbar.dart';
import 'package:book_store/admin/authors/authors.dart';
import 'package:book_store/admin/books/books.dart';
import 'package:book_store/feature/shop/screens/profile/profile.dart';
import 'package:book_store/feature/shop/screens/store/products/produc.dart';
import 'package:book_store/feature/shop/screens/wishlist/wishlist.dart';
import '/feature/shop/screens/home/home.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ProductTabPage extends StatefulWidget {
  const ProductTabPage({super.key, this.title = '', this.id = '0', this.role = 'user'});

  final String title;
  final String id;
  final String role;

  @override
  State<ProductTabPage> createState() => _ProductTabPageState();
}

class _ProductTabPageState extends State<ProductTabPage> with SingleTickerProviderStateMixin {
  final List<Widget> _screens = [];
  int _selectedIndex = 0;
  // a key so AnimatedSwitcher can identify children reliably
  final List<ValueKey<String>> _screenKeys = [
    const ValueKey('home'),
    const ValueKey('products'),
    const ValueKey('wishlist'),
    const ValueKey('profile'),
  ];

  @override
  void initState() {
    super.initState();
    // initialize screens with the same widgets you used — pass id/title/role where appropriate
    _screens.addAll([
      HomeScreen(title: widget.title, id: widget.id, role: widget.role),
      ProductsScreen(id: widget.id),
      WishListScreen(userId: widget.id),
      // show authors only if you want — fallback to profile to avoid missing import problems
      AuthorsPage(),
      // If you prefer Profile instead of Authors, comment previous and use:
      // ProfileScreen()
    ]);
  }

  void _onTap(int idx) {
    if (idx == _selectedIndex) return;
    setState(() {
      _selectedIndex = idx;
    });
  }

  Widget _buildBottomNavigation(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = Theme.of(context).colorScheme.primary;
    final unselectedColor = isDark ? Colors.white70 : Colors.black54;

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: BottomNavigationBar(
        elevation: 0,
        currentIndex: _selectedIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        selectedItemColor: selectedColor,
        unselectedItemColor: unselectedColor,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        items: const [
          BottomNavigationBarItem(icon: Icon(Iconsax.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Iconsax.book), label: 'Books'),
          BottomNavigationBarItem(icon: Icon(Iconsax.heart), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Iconsax.user), label: 'Authors'),
        ],
      ),
    );
  }

  // custom transition builder used by AnimatedSwitcher
  Widget _transitionBuilder(Widget child, Animation<double> animation) {
    // combine fade and slide + small scale
    final fade = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
    final slide = Tween<Offset>(begin: const Offset(0.04, 0.0), end: Offset.zero)
        .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
    final scale = Tween<double>(begin: 0.98, end: 1.0).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: ScaleTransition(scale: scale, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // keep a safe index if screens list shorter/longer
    final safeIndex = (_selectedIndex >= 0 && _selectedIndex < _screens.length) ? _selectedIndex : 0;

    return Scaffold(
      // appBar: AppBar(), // if you want the appBar, uncomment
      body: SafeArea(
        child: Column(
          children: [
            // top small header row (keeps same theme between pages)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Row(
                children: [
                  Text(widget.title.isEmpty ? 'Book Store' : widget.title,
                      style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  // simple profile quick action
                  IconButton(
                    onPressed: () {
                      // keep existing nav pattern
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen()));
                    },
                    icon: const Icon(Iconsax.user),
                  )
                ],
              ),
            ),

            // animated content area
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                transitionBuilder: _transitionBuilder,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      ...previousChildren,
                      if (currentChild != null) currentChild,
                    ],
                  );
                },
                child: KeyedSubtree(
                  key: _screenKeys[safeIndex],
                  child: _screens[safeIndex],
                ),
              ),
            ),

            // bottom navigation bar (rounded container)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0, left: 8, right: 8),
              child: _buildBottomNavigation(context),
            ),
          ],
        ),
      ),
    );
  }
}
