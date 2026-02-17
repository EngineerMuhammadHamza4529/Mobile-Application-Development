import 'package:book_store/admin/authors/authors.dart';
import 'package:book_store/admin/books/books.dart';
import 'package:book_store/admin/category/category.dart';
import 'package:book_store/admin/customers/customers.dart';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  final List<_AdminItem> _items = [
    _AdminItem(
      title: 'Books',
      subtitle: 'Click here to check books',
      icon: Iconsax.book,
      pageBuilder: (context) => const BooksPage(),
    ),
    _AdminItem(
      title: 'Category',
      subtitle: 'Click here to check categories',
      icon: Iconsax.briefcase,
      pageBuilder: (context) => const CategoriesPage(),
    ),
    _AdminItem(
      title: 'Authors',
      subtitle: 'Click here to check authors',
      icon: Iconsax.user,
      pageBuilder: (context) => const AuthorsPage(),
    ),
    _AdminItem(
      title: 'Users',
      subtitle: 'Click here to check users',
      icon: Iconsax.user_tag,
      pageBuilder: (context) => const CustomersPage(),
    ),
  ];

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    // start entrance animation
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimatedCard(int index, _AdminItem item) {
    // stagger each item slightly
    final start = (index * 0.08).clamp(0.0, 0.6);
    final end = (start + 0.6).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: Curves.easeOut),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final opacity = animation.value;
        final offset = 20 * (1 - animation.value);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, offset),
            child: child,
          ),
        );
      },
      child: AdminPanelCard(
        title: item.title,
        subTitle: item.subtitle,
        icon: Icon(item.icon, color: Theme.of(context).colorScheme.primary),
        onTap: () {
          final route = MaterialPageRoute(builder: (context) => item.pageBuilder(context));
          Navigator.push(context, route);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, title: const Text('Admin Panel')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace, vertical: TSizes.defultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Admin Panel',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),
              // animated list of admin cards
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: TSizes.spaceBtwInputFields),
                  itemBuilder: (context, index) => _buildAnimatedCard(index, _items[index]),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminPanelCard extends StatelessWidget {
  const AdminPanelCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.onTap,
    this.applyMargin = false,
    this.showActions = false,
    this.deleteOnPress,
    this.updateOnPress,
  });

  final String title;
  final String subTitle;
  final bool applyMargin;
  final Widget icon;
  final VoidCallback onTap;
  final bool showActions;
  final VoidCallback? deleteOnPress;
  final VoidCallback? updateOnPress;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? Colors.grey[900] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final mutedColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
      child: Material(
        color: backgroundColor,
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: Theme.of(context).colorScheme.primary.withOpacity(0.08),
          highlightColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // icon circle
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: icon),
                ),
                const SizedBox(width: 16),
                // title + subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          )),
                      const SizedBox(height: 6),
                      Text(subTitle,
                          style: TextStyle(
                            color: mutedColor,
                          )),
                    ],
                  ),
                ),
                // optional actions
                if (showActions)
                  Row(
                    children: [
                      IconButton(
                        onPressed: updateOnPress,
                        icon: Icon(Iconsax.setting, color: mutedColor),
                      ),
                      IconButton(
                        onPressed: deleteOnPress,
                        icon: Icon(Iconsax.trash, color: Colors.redAccent),
                      ),
                    ],
                  )
                else
                  // chevron
                  Icon(Iconsax.arrow_right_2, color: mutedColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// small model for items so the list is tidy
class _AdminItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder pageBuilder;

  const _AdminItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.pageBuilder,
  });
}
