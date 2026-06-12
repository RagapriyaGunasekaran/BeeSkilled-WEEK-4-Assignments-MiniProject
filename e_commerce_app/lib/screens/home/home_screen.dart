import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;
import '../../app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/product_service.dart';
import '../../models/product.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  List<String> _categories = ['All'];
  List<Product> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final cats = await _productService.getCategories();
    setState(() {
      _categories = ['All', ...cats];
    });
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }
    setState(() => _isSearching = true);
    final results = await _productService.searchProducts(query);
    setState(() => _searchResults = results);
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mocha Shop'),
        actions: [
          // Dark mode toggle
          IconButton(
            icon: Icon(themeProvider.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => themeProvider.toggleTheme(),
          ),

          // Cart icon with badge
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: badges.Badge(
              badgeContent: Text(
                '${cartProvider.totalQuantity}',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              showBadge: cartProvider.totalQuantity > 0,
              badgeStyle: const badges.BadgeStyle(
                badgeColor: AppColors.darkBerry,
              ),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => context.push('/cart'),
              ),
            ),
          ),
        ],
      ),

      // Drawer
      drawer: _buildDrawer(context, authProvider, themeProvider),

      body: Column(
        children: [
          // Search + greeting section
          Container(
            color: AppColors.mochaBerry,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${authProvider.user?.displayName?.split(' ').first ?? 'Shopper'} 👋',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                const Text(
                  'What are you looking for?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: _search,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: TextStyle(color: Colors.grey.shade500),
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.mochaBerry),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                color: AppColors.warmGrey),
                            onPressed: () {
                              _searchController.clear();
                              _search('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ],
            ),
          ),

          // Category chips
          if (!_isSearching)
            Container(
              height: 52,
              color: Theme.of(context).scaffoldBackgroundColor,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: AppColors.mochaBerry,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.darkBerry,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
            ),

          // Product grid
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : _buildProductGrid(),
          ),
        ],
      ),
    );
  }

  // ── Product Grid ──────────────────────────────────────────────────────────

  Widget _buildProductGrid() {
    final stream = _selectedCategory == 'All'
        ? _productService.getProducts()
        : _productService.getProductsByCategory(_selectedCategory);

    return StreamBuilder<List<Product>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: AppColors.mochaBerry));
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined,
                    size: 64,
                    color: AppColors.mochaBerry.withOpacity(0.4)),
                const SizedBox(height: 12),
                Text('No products found',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) =>
              _ProductCard(product: products[index]),
        );
      },
    );
  }

  // ── Search Results ────────────────────────────────────────────────────────

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: 64,
                color: AppColors.mochaBerry.withOpacity(0.4)),
            const SizedBox(height: 12),
            Text('No results found',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) =>
          _ProductCard(product: _searchResults[index]),
    );
  }

  // ── Drawer ────────────────────────────────────────────────────────────────

  Widget _buildDrawer(BuildContext context, AuthProvider authProvider,
      ThemeProvider themeProvider) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration:
                const BoxDecoration(color: AppColors.mochaBerry),
            accountName: Text(
                authProvider.user?.displayName ?? 'Guest',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            accountEmail:
                Text(authProvider.user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.softVanilla,
              child: Text(
                (authProvider.user?.displayName ?? 'G')[0].toUpperCase(),
                style: const TextStyle(
                    color: AppColors.mochaBerry,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          
          
          ListTile(
            leading:
                const Icon(Icons.home_outlined, color: AppColors.mochaBerry),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              context.go('/home');
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined,
                color: AppColors.mochaBerry),
            title: const Text('My Cart'),
            onTap: () {
              Navigator.pop(context);
              context.push('/cart');
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined,
                color: AppColors.mochaBerry),
            title: const Text('My Orders'),
            onTap: () {
              Navigator.pop(context);
              context.push('/orders');
            },
          ),
          ListTile(
            leading: Icon(
                themeProvider.isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: AppColors.mochaBerry),
            title: Text(
                themeProvider.isDark ? 'Light Mode' : 'Dark Mode'),
            onTap: () => themeProvider.toggleTheme(),
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading:
                const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout',
                style: TextStyle(color: AppColors.error)),
            onTap: () async {
              Navigator.pop(context);
              await authProvider.logout();
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ── Product Card Widget ───────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final inCart = cartProvider.isInCart(product.id);

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.softVanilla,
                      child: const Icon(Icons.image_not_supported_outlined,
                          color: AppColors.warmGrey, size: 40),
                    ),
                  ),
                  // In cart indicator
                  if (inCart)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.mochaBerry,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check,
                            color: Colors.white, size: 12),
                      ),
                    ),
                ],
              ),
            ),

            // Product info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.category,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${product.price.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: AppColors.mochaBerry,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      // Add to cart button
                      GestureDetector(
                        onTap: () {
                          context.read<CartProvider>().addItem(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart'),
                              backgroundColor: AppColors.mochaBerry,
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: inCart
                                ? AppColors.mochaBerry
                                : AppColors.softVanilla,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppColors.mochaBerry, width: 1.5),
                          ),
                          child: Icon(
                            inCart
                                ? Icons.shopping_cart
                                : Icons.add_shopping_cart_outlined,
                            color: inCart
                                ? Colors.white
                                : AppColors.mochaBerry,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}