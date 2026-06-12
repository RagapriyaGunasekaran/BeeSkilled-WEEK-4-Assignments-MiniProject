import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../app_theme.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/cart_item.dart';
import '../../services/order_service.dart';
import '../../services/notification_service.dart';


class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final OrderService _orderService = OrderService();
  bool _isPlacingOrder = false;
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }
  String _selectedPayment = 'UPI / GPay / PhonePe';

Future<bool> _showMockPaymentDialog(double total) async {
  String tempSelected = _selectedPayment;

  return await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mochaBerry.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.payment_rounded,
                  color: AppColors.mochaBerry, size: 22),
            ),
            const SizedBox(width: 10),
            const Text('Choose Payment'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),

            // Payment options
            _PaymentOption(
              icon: Icons.account_balance_wallet_outlined,
              label: 'UPI / GPay / PhonePe',
              isSelected: tempSelected == 'UPI / GPay / PhonePe',
              onTap: () => setDialogState(
                  () => tempSelected = 'UPI / GPay / PhonePe'),
            ),
            _PaymentOption(
              icon: Icons.credit_card_outlined,
              label: 'Credit / Debit Card',
              isSelected: tempSelected == 'Credit / Debit Card',
              onTap: () => setDialogState(
                  () => tempSelected = 'Credit / Debit Card'),
            ),
            _PaymentOption(
              icon: Icons.account_balance_outlined,
              label: 'Net Banking',
              isSelected: tempSelected == 'Net Banking',
              onTap: () =>
                  setDialogState(() => tempSelected = 'Net Banking'),
            ),
            _PaymentOption(
              icon: Icons.money_outlined,
              label: 'Cash on Delivery',
              isSelected: tempSelected == 'Cash on Delivery',
              onTap: () => setDialogState(
                  () => tempSelected = 'Cash on Delivery'),
            ),

            const SizedBox(height: 12),

            // Total payable box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.mochaBerry.withOpacity(0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.mochaBerry.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Payable',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warmGrey)),
                      const SizedBox(height: 2),
                      Text(
                        '₹${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.mochaBerry,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('100% Secure',
                        style: TextStyle(
                            color: AppColors.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.warmGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(130, 44)),
            onPressed: () {
              setState(() => _selectedPayment = tempSelected);
              Navigator.pop(context, true);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outlined, size: 16),
                const SizedBox(width: 6),
                const Text('Pay Now'),
              ],
            ),
          ),
        ],
      ),
    ),
  ) ?? false;
}
  

  
  Future<void> _placeOrder(
    CartProvider cartProvider, String userId) async {
  if (cartProvider.items.isEmpty) return;

  // Step 1: Get address
  final address = await _showAddressDialog();
  if (address == null || address.trim().isEmpty) return;

  // Step 2: Show mock payment
  const deliveryFee = 49.0;
  final total = cartProvider.totalAmount + deliveryFee;
  final paid = await _showMockPaymentDialog(total);
  if (!paid) return;

  // Step 3: Show processing animation
  if (mounted) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.mochaBerry),
              SizedBox(height: 16),
              Text('Processing payment...',
                  style: TextStyle(color: AppColors.warmGrey)),
            ],
          ),
        ),
      ),
    );
  }

  // Simulate payment delay
  await Future.delayed(const Duration(seconds: 2));
  if (mounted) Navigator.pop(context); // close processing dialog

  setState(() => _isPlacingOrder = true);

  try {
    final orderId = await _orderService.placeOrder(
      userId: userId,
      cartItems: cartProvider.items.values.toList(),
      totalAmount: total,
      shippingAddress: address,
      paymentMethod: _selectedPayment,
    );

    await NotificationService.showOrderNotification(
      title: 'Payment Successful! 🎉',
      body:
          'Order #${orderId.substring(0, 8).toUpperCase()} confirmed via $_selectedPayment.',
    );

    cartProvider.clearCart();

    if (mounted) {
      setState(() => _isPlacingOrder = false);
      _showOrderSuccessDialog(orderId);
    }
  } catch (e) {
    setState(() => _isPlacingOrder = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

  Future<String?> _showAddressDialog() async {
    _addressController.clear();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Shipping Address'),
        content: TextField(
          controller: _addressController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText:
                'Enter your full address\n(House No, Street, City, PIN)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(80, 40)),
            onPressed: () =>
                Navigator.pop(context, _addressController.text),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showOrderSuccessDialog(String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 44),
            ),
            const SizedBox(height: 16),
            Text('Order Placed!',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Order ID: #${orderId.substring(0, 8).toUpperCase()}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Your order is being processed.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
  style: ElevatedButton.styleFrom(minimumSize: const Size(160, 44)),
  onPressed: () {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.go('/orders');
  },
  child: const Text('View Orders'),
),
TextButton(
  onPressed: () {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.go('/home');
  },
  child: const Text('Continue Shopping'),
),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final authProvider = context.watch<AuthProvider>();
    final cartItems = cartProvider.items.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('My Cart (${cartProvider.totalQuantity})'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (cartItems.isNotEmpty)
            TextButton(
              onPressed: () => _showClearCartDialog(cartProvider),
              child: const Text('Clear',
                  style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: cartItems.isEmpty
          ? _buildEmptyCart(context)
          : Column(
              children: [
                // Cart items list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return _CartItemCard(
                        item: item,
                        onIncrement: () =>
                            cartProvider.addItem(item.product),
                        onDecrement: () =>
                            cartProvider.removeItem(item.id),
                        onDelete: () =>
                            cartProvider.deleteItem(item.id),
                      );
                    },
                  ),
                ),

                // Order summary
                _buildOrderSummary(
                    context, cartProvider, authProvider),
              ],
            ),
    );
  }

  // ── Empty Cart ────────────────────────────────────────────────────────────

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 90,
              color: AppColors.mochaBerry.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text('Your cart is empty',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Add products to get started',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(180, 48)),
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Start Shopping'),
          ),
        ],
      ),
    );
  }

  // ── Order Summary ─────────────────────────────────────────────────────────

  Widget _buildOrderSummary(BuildContext context,
      CartProvider cartProvider, AuthProvider authProvider) {
    const deliveryFee = 49.0;
    final subtotal = cartProvider.totalAmount;
    final total = subtotal + deliveryFee;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.mochaBerry.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Summary rows
          _SummaryRow(
              label: 'Subtotal'
                  ' (${cartProvider.totalQuantity} items)',
              value: '₹${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _SummaryRow(
              label: 'Delivery Fee',
              value: '₹${deliveryFee.toStringAsFixed(0)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(),
          ),
          _SummaryRow(
            label: 'Total',
            value: '₹${total.toStringAsFixed(0)}',
            isBold: true,
          ),
          const SizedBox(height: 16),

          // Place order button
          ElevatedButton(
            onPressed: _isPlacingOrder
                ? null
                : () => _placeOrder(
                    cartProvider, authProvider.user!.uid),
            child: _isPlacingOrder
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Place Order'),
          ),
        ],
      ),
    );
  }

  // ── Clear Cart Dialog ─────────────────────────────────────────────────────

  void _showClearCartDialog(CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Cart?'),
        content: const Text(
            'All items will be removed from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40),
            ),
            onPressed: () {
              cartProvider.clearCart();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

// ── Cart Item Card ────────────────────────────────────────────────────────────

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onDelete;

  const _CartItemCard({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline,
            color: Colors.white, size: 28),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Product image
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  item.product.imageUrl,
                  width: 75,
                  height: 75,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 75,
                    height: 75,
                    color: AppColors.softVanilla,
                    child: const Icon(Icons.image_not_supported_outlined,
                        color: AppColors.warmGrey),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Product info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${item.product.price.toStringAsFixed(0)} each',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Subtotal
                        Text(
                          '₹${item.subtotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.mochaBerry,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),

                        // Quantity controls
                        Row(
                          children: [
                            _MiniButton(
                                icon: Icons.remove,
                                onTap: onDecrement),
                            Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 10),
                              child: Text(
                                '${item.quantity}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: AppColors.darkBerry,
                                ),
                              ),
                            ),
                            _MiniButton(
                                icon: Icons.add, onTap: onIncrement),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Mini Button ───────────────────────────────────────────────────────────────

class _MiniButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.mochaBerry.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: AppColors.mochaBerry.withOpacity(0.3)),
        ),
        child: Icon(icon, size: 16, color: AppColors.mochaBerry),
      ),
    );
  }
}

// ── Summary Row ───────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold
              ? Theme.of(context).textTheme.titleLarge
              : Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: isBold
              ? const TextStyle(
                  color: AppColors.mochaBerry,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )
              : Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}



// ── Payment Option Row ────────────────────────────────────────────────────────

class _PaymentOption extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_PaymentOption> createState() => _PaymentOptionState();
}

class _PaymentOptionState extends State<_PaymentOption> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? AppColors.mochaBerry.withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isSelected
                ? AppColors.mochaBerry
                : AppColors.mochaBerry.withOpacity(0.2),
            width: widget.isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(widget.icon,
                color: widget.isSelected
                    ? AppColors.mochaBerry
                    : AppColors.warmGrey,
                size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: widget.isSelected
                      ? FontWeight.w600
                      : FontWeight.normal,
                  color: widget.isSelected
                      ? AppColors.darkBerry
                      : AppColors.warmGrey,
                ),
              ),
            ),
            if (widget.isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.mochaBerry, size: 20),
          ],
        ),
      ),
    );
  }
}
