import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../app_theme.dart';
import '../../providers/cart_provider.dart';
import '../../services/product_service.dart';
import '../../models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ProductService _productService = ProductService();
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product?>(
      future: _productService.getProduct(widget.productId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
                child: CircularProgressIndicator(
                    color: AppColors.mochaBerry)),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product')),
            body: const Center(child: Text('Product not found.')),
          );
        }

        final product = snapshot.data!;
        return _buildContent(context, product);
      },
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final cartProvider = context.watch<CartProvider>();
    final inCart = cartProvider.isInCart(product.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Sliver App Bar with product image ──
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.mochaBerry,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_rounded,
                    color: AppColors.mochaBerry, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => context.push('/cart'),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shopping_cart_outlined,
                      color: AppColors.mochaBerry, size: 20),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.softVanilla,
                  child: const Icon(Icons.image_not_supported_outlined,
                      size: 80, color: AppColors.warmGrey),
                ),
              ),
            ),
          ),

          // ── Product details ──
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category chip
                    Chip(
                      label: Text(product.category,
                          style: const TextStyle(
                              color: AppColors.mochaBerry,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      backgroundColor:
                          AppColors.mochaBerry.withOpacity(0.1),
                      side: BorderSide.none,
                      padding: EdgeInsets.zero,
                    ),

                    const SizedBox(height: 8),

                    // Product name
                    Text(product.name,
                        style:
                            Theme.of(context).textTheme.headlineMedium),

                    const SizedBox(height: 10),

                    // Rating row
                    Row(
                      children: [
                        // Stars
                        ...List.generate(5, (index) {
                          if (index < product.rating.floor()) {
                            return const Icon(Icons.star_rounded,
                                color: Color(0xFFFFA726), size: 20);
                          } else if (index < product.rating) {
                            return const Icon(Icons.star_half_rounded,
                                color: Color(0xFFFFA726), size: 20);
                          }
                          return const Icon(Icons.star_outline_rounded,
                              color: Color(0xFFFFA726), size: 20);
                        }),
                        const SizedBox(width: 6),
                        Text(
                          '${product.rating} (${product.reviewCount} reviews)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Price + availability
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.mochaBerry,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: product.isAvailable
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            product.isAvailable
                                ? '● In Stock'
                                : '● Out of Stock',
                            style: TextStyle(
                              color: product.isAvailable
                                  ? AppColors.success
                                  : AppColors.error,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Description
                    Text('Description',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(height: 1.6),
                    ),

                    const SizedBox(height: 24),

                    // Quantity selector
                    Text('Quantity',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _QuantityButton(
                          icon: Icons.remove,
                          onTap: () {
                            if (_quantity > 1) {
                              setState(() => _quantity--);
                            }
                          },
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColors.mochaBerry.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_quantity',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkBerry,
                            ),
                          ),
                        ),
                        _QuantityButton(
                          icon: Icons.add,
                          onTap: () => setState(() => _quantity++),
                        ),
                      ],
                    ),

                    const SizedBox(height: 100), // Bottom padding for button
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Bottom Add to Cart bar ──
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: AppColors.mochaBerry.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Total price
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Price',
                    style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  '₹${(product.price * _quantity).toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppColors.mochaBerry,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 20),

            // Add to cart button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: product.isAvailable
                    ? () {
                        for (int i = 0; i < _quantity; i++) {
                          context.read<CartProvider>().addItem(product);
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                '$_quantity × ${product.name} added to cart'),
                            backgroundColor: AppColors.mochaBerry,
                            behavior: SnackBarBehavior.floating,
                            action: SnackBarAction(
                              label: 'View Cart',
                              textColor: AppColors.softVanilla,
                              onPressed: () => context.push('/cart'),
                            ),
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                    inCart ? Icons.shopping_cart : Icons.add_shopping_cart),
                label: Text(inCart ? 'Add More' : 'Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quantity Button ───────────────────────────────────────────────────────────

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QuantityButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.mochaBerry.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: AppColors.mochaBerry.withOpacity(0.3)),
        ),
        child: Icon(icon, color: AppColors.mochaBerry, size: 20),
      ),
    );
  }
}